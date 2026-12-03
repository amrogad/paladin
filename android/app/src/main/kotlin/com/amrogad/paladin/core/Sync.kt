package com.amrogad.paladin.core

import org.bouncycastle.crypto.agreement.jpake.JPAKEParticipant
import org.bouncycastle.crypto.agreement.jpake.JPAKEPrimeOrderGroups
import org.bouncycastle.crypto.agreement.jpake.JPAKERound1Payload
import org.bouncycastle.crypto.agreement.jpake.JPAKERound2Payload
import org.bouncycastle.crypto.agreement.jpake.JPAKERound3Payload
import org.bouncycastle.crypto.digests.SHA256Digest
import org.json.JSONArray
import org.json.JSONObject
import java.io.DataInputStream
import java.io.DataOutputStream
import java.io.EOFException
import java.io.File
import java.math.BigInteger
import java.net.DatagramPacket
import java.net.DatagramSocket
import java.net.InetAddress
import java.net.InetSocketAddress
import java.net.ServerSocket
import java.net.Socket
import java.security.MessageDigest
import java.security.SecureRandom
import java.util.Base64
import java.util.concurrent.atomic.AtomicBoolean
import java.util.concurrent.atomic.AtomicInteger
import javax.crypto.Cipher
import javax.crypto.Mac
import javax.crypto.spec.GCMParameterSpec
import javax.crypto.spec.SecretKeySpec
import kotlin.concurrent.thread

/** Wi-Fi sync between paired devices. Nothing leaves the local network: devices find each other with broadcast
 *  beacons, then swap the events the other one is missing over an encrypted connection. Pairing uses a 6-digit code
 *  with J-PAKE, so the code can't be guessed by someone listening. */
object Wire {
    const val BEACON_PORT = 48761
    const val SYNC_PORT = 48762
    const val PAIR_PORT = 48763
    const val BEACON_EVERY_MS = 20_000L
    const val PAIR_WINDOW_MS = 10 * 60_000L
    const val MAX_FRAME = 8 * 1024 * 1024
    /** The first message from a stranger is small; nothing bigger is read before it proves the group key. */
    const val MAX_HELLO = 64 * 1024
    /** Connections handled at once, so a flood on the same Wi-Fi can't use up memory or threads. */
    const val MAX_CONNECTIONS = 4
    /** Pairing offers remembered at once. */
    const val MAX_OFFERS = 16
    /** 3: pairing says what each phone is for. 2: AES-GCM and J-PAKE, synced the same way. 1 was the Rust core's
     *  ChaCha20 and SPAKE2, which this build can't talk to. */
    const val PROTOCOL = 4L
    /** From protocol 4 on, a child's phone sends a report after the events. */
    const val REPORTS_FROM = 4L
    const val MAX_REPORT = 512 * 1024

    private val random = SecureRandom()

    fun randomBytes(n: Int) = ByteArray(n).also { random.nextBytes(it) }

    /** AES-256-GCM: a fresh 12-byte nonce, then the sealed text and its tag. */
    fun seal(key: ByteArray, plain: ByteArray): ByteArray {
        val nonce = randomBytes(12)
        val c = Cipher.getInstance("AES/GCM/NoPadding")
        c.init(Cipher.ENCRYPT_MODE, SecretKeySpec(key, "AES"), GCMParameterSpec(128, nonce))
        return nonce + c.doFinal(plain)
    }

    fun open(key: ByteArray, data: ByteArray): ByteArray {
        if (data.size < 12 + 16) throw SyncError("short message")
        return try {
            val c = Cipher.getInstance("AES/GCM/NoPadding")
            c.init(Cipher.DECRYPT_MODE, SecretKeySpec(key, "AES"), GCMParameterSpec(128, data, 0, 12))
            c.doFinal(data, 12, data.size - 12)
        } catch (e: Exception) {
            throw SyncError("this message wasn't sealed with our key")
        }
    }

    /** A tag that lets group members recognise each other's beacons without revealing the key. */
    fun groupTag(key: ByteArray): String {
        val mac = Mac.getInstance("HmacSHA256")
        mac.init(SecretKeySpec(key, "HmacSHA256"))
        return mac.doFinal("paladin beacon".toByteArray()).take(8).joinToString("") { "%02x".format(it.toInt() and 0xff) }
    }

    fun sha256(b: ByteArray): ByteArray = MessageDigest.getInstance("SHA-256").digest(b)

    fun send(s: Socket, data: ByteArray) {
        val out = DataOutputStream(s.getOutputStream())
        out.writeInt(data.size)
        out.write(data)
        out.flush()
    }

    fun recv(s: Socket, max: Int = MAX_FRAME): ByteArray {
        val input = DataInputStream(s.getInputStream())
        val len = input.readInt().toLong() and 0xFFFF_FFFFL
        if (len > max) throw SyncError("message too big")
        return ByteArray(len.toInt()).also { input.readFully(it) }
    }

    /** Reads another device's events one by one. Events this build doesn't understand (from a newer Paladin) stop
     *  that device's list there, so nothing after them is taken out of order; the rest still syncs. */
    fun parseEvents(raw: ByteArray): Pair<List<Event>, Boolean> {
        val items = parseValue(String(raw, Charsets.UTF_8)) as? JSONArray ?: throw SyncError("not a list of events")
        val list = (0 until items.length()).map { i ->
            val o = items.opt(i) as? JSONObject
            val seq = (o?.opt("seq") as? Number)?.takeIf { it is Int || it is Long }?.toLong()?.takeIf { it >= 0 } ?: 0
            Triple(o?.opt("device") as? String ?: "", seq, o)
        }.sortedWith(compareBy({ it.first }, { it.second }))
        val out = mutableListOf<Event>()
        val stopped = HashSet<String>()
        var unknown = false
        for ((device, _, o) in list) {
            if (device in stopped) continue
            try {
                out += Event.fromJson(o ?: throw BadData("not an event"))
            } catch (e: Exception) {
                unknown = true
                stopped += device
            }
        }
        return out to unknown
    }

    fun events(list: List<Event>): ByteArray = JSONArray().also { a -> list.forEach { a.put(it.toJson()) } }.toString().toByteArray()

    private fun hex(b: BigInteger) = b.toString(16)
    private fun big(o: JSONObject, k: String) = BigInteger(o.text(k), 16)
    private fun bigs(o: JSONObject, k: String): Array<BigInteger> {
        val a = o.array(k)
        return Array(a.length()) { BigInteger(a.getString(it), 16) }
    }
    private fun hexes(b: Array<BigInteger>) = JSONArray(b.map { hex(it) })

    fun round1(p: JPAKERound1Payload): ByteArray = JSONObject().put("id", p.participantId).put("gx1", hex(p.gx1)).put("gx2", hex(p.gx2))
        .put("zkp1", hexes(p.knowledgeProofForX1)).put("zkp2", hexes(p.knowledgeProofForX2)).toString().toByteArray()

    fun round1(b: ByteArray): JPAKERound1Payload = parseObject(String(b, Charsets.UTF_8)).let {
        JPAKERound1Payload(it.text("id"), big(it, "gx1"), big(it, "gx2"), bigs(it, "zkp1"), bigs(it, "zkp2"))
    }

    fun round2(p: JPAKERound2Payload): ByteArray =
        JSONObject().put("id", p.participantId).put("a", hex(p.a)).put("zkp", hexes(p.knowledgeProofForX2s)).toString().toByteArray()

    fun round2(b: ByteArray): JPAKERound2Payload = parseObject(String(b, Charsets.UTF_8)).let {
        JPAKERound2Payload(it.text("id"), big(it, "a"), bigs(it, "zkp"))
    }

    fun round3(p: JPAKERound3Payload): ByteArray = JSONObject().put("id", p.participantId).put("mac", hex(p.macTag)).toString().toByteArray()

    fun round3(b: ByteArray): JPAKERound3Payload = parseObject(String(b, Charsets.UTF_8)).let { JPAKERound3Payload(it.text("id"), big(it, "mac")) }

    fun participant(id: String, code: String) =
        JPAKEParticipant(id, code.toCharArray(), JPAKEPrimeOrderGroups.NIST_3072, SHA256Digest(), random)

    const val SHOW = "paladin-show"
    const val JOIN = "paladin-join"

    /** The longest any one connection may take, so a peer that trickles bytes can't hold a thread forever. */
    const val CONNECTION_MS = 60_000L

    private val closer = java.util.concurrent.Executors.newSingleThreadScheduledExecutor { r -> Thread(r, "paladin-deadline").apply { isDaemon = true } }

    /** Runs `work` on `s`, closing the socket once the connection has taken too long. */
    fun <T> withDeadline(s: Socket, work: () -> T): T {
        val timer = closer.schedule({ runCatching { s.close() } }, CONNECTION_MS, java.util.concurrent.TimeUnit.MILLISECONDS)
        try {
            return work()
        } finally {
            timer.cancel(false)
        }
    }

    /** The code as typed, with any digits (Arabic-Indic too) read as 0 to 9. */
    fun digits(code: String): String = code.trim().map { c -> Character.digit(c, 10).takeIf { it >= 0 }?.let { '0' + it } ?: c }.joinToString("")
}

class SyncError(message: String) : Exception(message)

/** What a phone is for: its owner's own protection, a child's, or a parent's phone that manages children's phones. */
object Role {
    const val SELF = "self"
    const val CHILD = "child"
    const val PARENT = "parent"
    val ALL = setOf(SELF, CHILD, PARENT)
}

/** How a pairing ends, from what each phone is for. */
sealed class Pairs {
    /** Two phones of the same person: one group, one set of rules. */
    object Share : Pairs()
    /** This is the child's phone; the other one manages it. */
    object TheyManage : Pairs()
    /** The other is the child's phone; this one keeps a copy of its rules and manages them. */
    object WeManage : Pairs()
    class No(val why: String) : Pairs()

    companion object {
        /** `share` is whether a phone may share its own rules right now: joining merges both histories, so a new
         *  phone's own choices could loosen the group, and that waits the time lock as it always did. */
        fun of(mine: String, myShare: Boolean, theirs: String, theirShare: Boolean): Pairs = when {
            mine !in Role.ALL || theirs !in Role.ALL -> No("Update Paladin on both phones, then pair them again.")
            mine == Role.CHILD && theirs == Role.CHILD -> No("Both phones are set up for a child. Pair each one with a parent's phone instead.")
            mine == Role.CHILD -> TheyManage
            theirs == Role.CHILD -> WeManage
            mine == Role.PARENT || theirs == Role.PARENT -> No("A parent's phone pairs with children's phones only.")
            myShare && theirShare -> Share
            else -> No("Pairing two of your own phones waits the time lock. On each phone, tap Ask to pair my own phone, then pair once both are ready.")
        }
    }
}

/** Wi-Fi sync for this phone's own store and the copies of the children's stores it manages. Every use of a store
 *  takes that store's lock (`synchronized(store)`). */
class Engine private constructor(
    private val home: Store,
    private val kidsDir: File?,
    private val role: () -> String,
    private val mayShare: () -> Boolean,
    private val onChange: () -> Unit,
    /** A child's phone's report for its parents: its apps, its hidden apps and what isn't working. Never what
     *  it browses. */
    private val report: () -> JSONObject?,
) {
    private class Offer(val name: String, val device: String, val ip: String, val port: Int, val role: String, val seen: Long)
    private class Pairing(val code: String, val until: Long)
    private class Heard(val ip: InetAddress, val port: Int, val at: Long)

    /** Copies of the children's groups this phone manages, by group id. */
    private val kids = java.util.concurrent.ConcurrentHashMap<String, Store>()
    private val offers = LinkedHashMap<String, Offer>()
    @Volatile private var pairing: Pairing? = null
    /** Wrong codes in the current pairing window. */
    @Volatile private var failures = 0
    /** Last sync with each device, by "group/device". */
    private val lastSync = HashMap<String, Long>()
    /** Where each device's beacon last came from, by "group/device", so a change can go out at once. */
    private val heardAt = HashMap<String, Heard>()
    private val stopped = AtomicBoolean(false)
    /** Sync connections being handled right now. */
    private val busy = AtomicInteger(0)
    private val sockets = mutableListOf<java.io.Closeable>()

    /** Set when another device sent events from a newer Paladin; this one should update. */
    @Volatile var newerPeer = false

    /** What the last pairing came to on this phone while it showed a code, for the pairing screen. */
    @Volatile var news: String? = null

    init {
        kidsDir?.listFiles()?.filter { it.isDirectory }?.sorted()?.forEach { d -> openKid(d)?.let { kids[d.name] = it } }
    }

    private fun openKid(dir: File): Store? = try {
        val events = File(dir, "events.jsonl")
        if (!File(dir, "meta.json").exists() || !events.exists() || events.length() == 0L) {
            null
        } else {
            Store.open(dir, home.meta.name, Settings(), Clock.now()).takeIf { it.meta.groupKey != null && it.meta.groupId == dir.name }
        }
    } catch (e: Exception) {
        null
    }

    private fun elapsed(since: Long) = System.nanoTime() - since
    private fun ms(n: Long) = n * 1_000_000

    fun stop() {
        stopped.set(true)
        synchronized(sockets) { sockets.forEach { runCatching { it.close() } } }
    }

    private fun stores(): List<Store> = listOf(home) + kids.values.toList()

    private fun keyOf(st: Store): ByteArray? {
        val b64 = synchronized(st) { st.meta.groupKey } ?: return null
        return try {
            Base64.getDecoder().decode(b64).takeIf { it.size == 32 }
        } catch (e: IllegalArgumentException) {
            null
        }
    }

    private fun groupOf(st: Store): String = synchronized(st) { st.meta.groupId } ?: ""

    fun paired() = stores().any { keyOf(it) != null }

    /** The copy of a child's group this phone manages, or null. */
    fun kid(group: String): Store? = kids[group]

    fun kidGroups(): List<String> = kids.keys.sorted()

    /** Binds a port, trying again while the network isn't up yet (at boot). */
    private fun <T : java.io.Closeable> bindRetrying(make: () -> T, bind: (T) -> Unit): T? {
        while (!stopped.get()) {
            val s = make()
            try {
                bind(s)
                synchronized(sockets) { sockets += s }
                return s
            } catch (e: Exception) {
                runCatching { s.close() }
                Thread.sleep(15_000)
            }
        }
        return null
    }

    /** A pause after a failed accept, so a socket that keeps failing can't spin the CPU. */
    private fun breather() = runCatching { Thread.sleep(1_000) }

    private fun listenSync() {
        val server = bindRetrying({ ServerSocket().apply { reuseAddress = true } }) { it.bind(InetSocketAddress(Wire.SYNC_PORT)) } ?: return
        while (!stopped.get()) {
            val s = try {
                server.accept()
            } catch (e: Exception) {
                breather()
                continue
            }
            // Before pairing there is nobody to sync with; strangers are turned away before anything is read.
            if (!paired() || busy.get() >= Wire.MAX_CONNECTIONS) {
                runCatching { s.close() }
                continue
            }
            busy.incrementAndGet()
            thread(isDaemon = true, name = "paladin-sync-in") {
                try {
                    s.use {
                        it.soTimeout = 15_000
                        Wire.withDeadline(it) { exchange(it) }
                    }
                } catch (e: Throwable) {
                    // Whatever a peer sends, this thread ends quietly; it must never take the guard's process down.
                } finally {
                    busy.decrementAndGet()
                }
            }
        }
    }

    private fun hello(st: Store): ByteArray {
        val r = role()
        return synchronized(st) {
            JSONObject().put("device", st.meta.device).put("have", JSONObject(st.have() as Map<*, *>))
                .put("name", st.meta.name).put("v", Wire.PROTOCOL).put("role", r)
        }.toString().toByteArray()
    }

    /** Swaps missing events with a peer. Both sides end with the same events. The connecting side names the
     *  store (`to`); the listening side finds it from the first message, which opens with one group's key only. */
    internal fun exchange(s: Socket, to: Store? = null): Int {
        val store: Store
        val key: ByteArray
        val theirs: JSONObject
        if (to != null) {
            store = to
            key = keyOf(to) ?: throw SyncError("not paired")
            Wire.send(s, Wire.seal(key, hello(to)))
            theirs = parseObject(String(Wire.open(key, Wire.recv(s, Wire.MAX_HELLO)), Charsets.UTF_8))
        } else {
            val first = Wire.recv(s, Wire.MAX_HELLO)
            val found = stores().firstNotNullOfOrNull { st ->
                val k = keyOf(st) ?: return@firstNotNullOfOrNull null
                try {
                    Triple(st, k, Wire.open(k, first))
                } catch (e: SyncError) {
                    null
                }
            } ?: throw SyncError("this message wasn't sealed with our key")
            store = found.first
            key = found.second
            theirs = parseObject(String(found.third, Charsets.UTF_8))
            Wire.send(s, Wire.seal(key, hello(store)))
        }
        if (theirs.longOr("v", 0) > Wire.PROTOCOL) newerPeer = true
        val device = theirs.text("device")
        if (device == synchronized(store) { store.meta.device }) throw SyncError("that was this device's own message")
        val name = if (theirs.has("name")) theirs.text("name") else ""
        val role = (theirs.opt("role") as? String)?.takeIf { it in Role.ALL } ?: ""
        val have = HashMap<String, Long>()
        val h = theirs.obj("have")
        for (k in h.keys()) have[k] = h.unsigned(k)
        val outgoing = synchronized(store) { store.missingFor(have) }
        Wire.send(s, Wire.seal(key, Wire.events(outgoing)))
        val (incoming, unknown) = Wire.parseEvents(Wire.open(key, Wire.recv(s)))
        if (unknown) newerPeer = true
        val added = synchronized(store) {
            val added = store.merge(incoming)
            runCatching { store.rememberPeer(device, short(name), role) }
            added
        }
        if (theirs.longOr("v", 0) >= Wire.REPORTS_FROM) swapReports(s, key, store, role)
        synchronized(lastSync) { lastSync["${groupOf(store)}/$device"] = System.nanoTime() }
        if (added > 0) onChange()
        return added
    }

    /** A child's phone sends its report to the phone managing it; every other phone sends an empty one. The copy
     *  of a child's rules keeps the last report beside it. */
    private fun swapReports(s: Socket, key: ByteArray, store: Store, theirRole: String) {
        val mine = if (store === home && role() == Role.CHILD) runCatching { report() }.getOrNull() else null
        Wire.send(s, Wire.seal(key, (mine ?: JSONObject()).toString().toByteArray()))
        val got = parseObject(String(Wire.open(key, Wire.recv(s, Wire.MAX_REPORT)), Charsets.UTF_8))
        if (store === home || theirRole != Role.CHILD || got.length() == 0) return
        val dir = kidsDir?.let { File(it, groupOf(store)) } ?: return
        got.put("heard", Clock.now())
        synchronized(store) { if (dir.isDirectory) writeAtomic(File(dir, "report.json"), got.toString().toByteArray()) }
    }

    /** The last report from a child's phone managed here, with `heard` (when it came, in seconds), or null. */
    fun report(group: String): JSONObject? {
        val st = kids[group] ?: return null
        val f = kidsDir?.let { File(File(it, group), "report.json") } ?: return null
        return synchronized(st) { readText(f) }?.let { runCatching { parseObject(it) }.getOrNull() }
    }

    internal fun syncWith(ip: InetAddress, port: Int, store: Store = home): Int = Socket().use { s ->
        Wire.withDeadline(s) {
            s.connect(InetSocketAddress(ip, port), 5_000)
            s.soTimeout = 15_000
            exchange(s, store)
        }
    }

    /** Syncs on a thread of its own, one at a time, so a slow peer never holds up the beacons. */
    private val syncing = AtomicBoolean(false)

    private fun syncInBackground(store: Store, ip: InetAddress, port: Int) {
        if (!syncing.compareAndSet(false, true)) return
        thread(isDaemon = true, name = "paladin-sync-out") {
            try {
                syncWith(ip, port, store)
            } catch (e: Throwable) {
            } finally {
                syncing.set(false)
            }
        }
    }

    /** Sends a change out now to every device of `store`'s group heard in the last few minutes, instead of
     *  waiting for the next beacon. */
    fun syncNow(store: Store) {
        val gid = groupOf(store)
        if (gid.isEmpty()) return
        val targets = synchronized(heardAt) { heardAt.filter { it.key.startsWith("$gid/") && elapsed(it.value.at) < ms(5 * 60_000) }.values.toList() }
        for (t in targets) {
            thread(isDaemon = true, name = "paladin-sync-now") { runCatching { syncWith(t.ip, t.port, store) } }
        }
    }

    private fun beacons() {
        val sock = bindRetrying({ DatagramSocket(null) }) {
            it.reuseAddress = true
            it.broadcast = true
            it.soTimeout = 1_000
            it.bind(InetSocketAddress(Wire.BEACON_PORT))
        } ?: return
        var lastSent = 0L
        var sentOnce = false
        val buf = ByteArray(2048)
        val everywhere = InetAddress.getByName("255.255.255.255")
        while (!stopped.get()) {
            val showing = pairing?.let { elapsed(it.until) < 0 } ?: false
            val every = if (showing) ms(2_000) else ms(Wire.BEACON_EVERY_MS)
            if (!sentOnce || elapsed(lastSent) >= every) {
                lastSent = System.nanoTime()
                sentOnce = true
                for (b in myBeacons(showing)) runCatching { sock.send(DatagramPacket(b, b.size, everywhere, Wire.BEACON_PORT)) }
            }
            val packet = DatagramPacket(buf, buf.size)
            try {
                sock.receive(packet)
            } catch (e: Exception) {
                continue
            }
            val beacon = try {
                parseObject(String(packet.data, 0, packet.length, Charsets.UTF_8))
            } catch (e: Exception) {
                continue
            }
            try {
                heard(beacon, packet.address)
            } catch (e: Throwable) {
            }
        }
    }

    /** One sync beacon for each group this phone is in, and a pairing one while a code shows. */
    private fun myBeacons(showing: Boolean): List<ByteArray> {
        val out = mutableListOf<ByteArray>()
        for (st in stores()) {
            val key = keyOf(st) ?: continue
            val device = synchronized(st) { st.meta.device }
            out += JSONObject().put("t", "sync").put("tag", Wire.groupTag(key)).put("device", device).put("port", Wire.SYNC_PORT).toString().toByteArray()
        }
        if (showing) {
            val (device, name) = synchronized(home) { home.meta.device to home.meta.name }
            out += JSONObject().put("t", "pair").put("name", name).put("device", device).put("port", Wire.PAIR_PORT).put("role", role())
                .toString().toByteArray()
        }
        return out
    }

    private fun heard(b: JSONObject, ip: InetAddress) {
        val device = b.text("device")
        val port = b.unsigned("port", 65535).toInt()
        when (b.text("t")) {
            "sync" -> {
                val tag = b.text("tag")
                val st = stores().firstOrNull { st -> keyOf(st)?.let { Wire.groupTag(it) == tag } ?: false } ?: return
                if (device == synchronized(st) { st.meta.device }) return
                val at = "${groupOf(st)}/$device"
                synchronized(heardAt) {
                    heardAt.values.removeAll { elapsed(it.at) >= ms(10 * 60_000) }
                    // The tag goes out in the clear, so a stranger could replay it with made-up names: only so many are kept.
                    if (heardAt.size < 64 || heardAt.containsKey(at)) heardAt[at] = Heard(ip, port, System.nanoTime())
                }
                val recent = synchronized(lastSync) { lastSync[at]?.let { elapsed(it) < ms(15_000) } ?: false }
                if (!recent) syncInBackground(st, ip, port)
            }
            "pair" -> {
                if (device == synchronized(home) { home.meta.device }) return
                val name = short(b.text("name"))
                val role = (b.opt("role") as? String)?.takeIf { it in Role.ALL } ?: ""
                synchronized(offers) {
                    offers.values.removeAll { elapsed(it.seen) >= ms(10_000) }
                    if (offers.size < Wire.MAX_OFFERS || offers.containsKey(device)) {
                        offers[device] = Offer(name, device, ip.hostAddress ?: "", port, role, System.nanoTime())
                    }
                }
            }
        }
    }

    /** Devices on this network that are showing a pairing code right now. */
    fun offers(): JSONArray = synchronized(offers) {
        offers.values.removeAll { elapsed(it.seen) >= ms(10_000) }
        JSONArray().also { a ->
            offers.values.forEach { a.put(JSONObject().put("name", it.name).put("device", it.device).put("ip", it.ip).put("port", it.port).put("role", it.role)) }
        }
    }

    /** Shows a code for another device to type in. */
    fun offerPairing(): String {
        val code = "%06d".format(SecureRandom().nextInt(1_000_000))
        failures = 0
        news = null
        pairing = Pairing(code, System.nanoTime() + ms(Wire.PAIR_WINDOW_MS))
        return code
    }

    fun stopPairing() {
        pairing = null
    }

    private fun listenPair() {
        val server = bindRetrying({ ServerSocket().apply { reuseAddress = true } }) { it.bind(InetSocketAddress(Wire.PAIR_PORT)) } ?: return
        while (!stopped.get()) {
            val s = try {
                server.accept()
            } catch (e: Exception) {
                breather()
                continue
            }
            s.use {
                val code = pairing?.takeIf { p -> elapsed(p.until) < 0 }?.code ?: return@use
                it.soTimeout = 20_000
                try {
                    news = Wire.withDeadline(it) { welcome(it, code) }
                    pairing = null
                    failures = 0
                } catch (e: Throwable) {
                    // Three wrong codes end the window, so the code can't be guessed online either.
                    failures++
                    if (failures >= 3) {
                        pairing = null
                        failures = 0
                    }
                }
            }
        }
    }

    /** The other side's name, kept short. */
    private fun short(name: String) = name.codePoints().limit(40).toArray().let { String(it, 0, it.size) }

    private fun say(s: Socket, k: ByteArray, o: JSONObject) = Wire.send(s, Wire.seal(k, o.toString().toByteArray()))

    private fun hear(s: Socket, k: ByteArray, max: Int = Wire.MAX_FRAME) = parseObject(String(Wire.open(k, Wire.recv(s, max)), Charsets.UTF_8))

    /** Who this phone is, for the other side of a pairing. */
    private fun me(kind: String): JSONObject {
        val r = role()
        return synchronized(home) { JSONObject().put("kind", kind).put("device", home.meta.device).put("name", home.meta.name).put("role", r) }
    }

    /** Makes the group for this phone's own rules, when it has none yet. */
    private fun ensureGroup() = synchronized(home) {
        if (home.meta.groupKey == null) {
            home.join(randomHex(8), Base64.getEncoder().encodeToString(Wire.randomBytes(32)), home.events.toList(), Clock.now())
        }
    }

    /** This phone's own group, with who's sending it. */
    private fun ownGroup(kind: String): JSONObject {
        ensureGroup()
        val o = me(kind)
        return synchronized(home) {
            o.put("group_id", home.meta.groupId).put("key", home.meta.groupKey)
                .put("events", JSONArray().also { a -> home.events.forEach { a.put(it.toJson()) } })
        }
    }

    private fun remember(st: Store, o: JSONObject) {
        val device = o.opt("device") as? String ?: return
        val role = (o.opt("role") as? String)?.takeIf { it in Role.ALL } ?: ""
        if (device.isNotEmpty() && device != synchronized(st) { st.meta.device }) {
            synchronized(st) { st.rememberPeer(device, short(o.opt("name") as? String ?: ""), role) }
        }
    }

    private fun nameIn(o: JSONObject) = short(o.opt("name") as? String ?: "").ifBlank { "the other phone" }

    /** Keeps a copy of a child's group sent at pairing, or brings an older copy up to date. */
    private fun adopt(g: JSONObject): Store {
        val dir = kidsDir ?: throw SyncError("this phone can't manage other phones")
        val gid = g.text("group_id")
        if (!Regex("[0-9a-f]{1,64}").matches(gid)) throw SyncError("that phone's group has an odd name")
        val key = g.text("key")
        val raw = try {
            Base64.getDecoder().decode(key)
        } catch (e: IllegalArgumentException) {
            null
        }
        if (raw?.size != 32) throw SyncError("that phone's group key isn't one")
        if (gid == groupOf(home)) throw SyncError("that phone already shares this phone's rules")
        val events = g.array("events").let { a -> (0 until a.length()).map { Event.fromJson(a.getJSONObject(it)) } }
        if (events.isEmpty()) throw SyncError("that phone sent no rules")
        val st = synchronized(kids) {
            kids[gid]?.also { synchronized(it) { it.merge(events) } }
                ?: synchronized(home) { Store.replica(File(dir, gid), home.meta.device, home.meta.name, gid, key, events) }.also { kids[gid] = it }
        }
        remember(st, g)
        return st
    }

    /** The showing side: proves the code with J-PAKE, hears what the other phone is for, then pairs to match.
     *  Returns what happened, in words. Throws when the code was wrong. */
    internal fun welcome(s: Socket, code: String): String {
        val p = Wire.participant(Wire.SHOW, code)
        Wire.send(s, Wire.round1(p.createRound1PayloadToSend()))
        p.validateRound1PayloadReceived(Wire.round1(Wire.recv(s, Wire.MAX_HELLO)))
        Wire.send(s, Wire.round2(p.createRound2PayloadToSend()))
        p.validateRound2PayloadReceived(Wire.round2(Wire.recv(s, Wire.MAX_HELLO)))
        val material = p.calculateKeyingMaterial()
        val proof = p.createRound3PayloadToSend(material)
        // The joining side proves it has the same code before anything of the group goes out.
        p.validateRound3PayloadReceived(Wire.round3(Wire.recv(s, Wire.MAX_HELLO)), material)
        Wire.send(s, Wire.round3(proof))
        val k = Wire.sha256(material.toByteArray())
        val them = hear(s, k, Wire.MAX_HELLO)
        val who = nameIn(them)
        return when (val o = Pairs.of(role(), mayShare(), them.opt("role") as? String ?: "", them.optBoolean("share", false))) {
            is Pairs.No -> {
                say(s, k, me("refused").put("why", o.why))
                o.why
            }
            Pairs.Share -> {
                say(s, k, ownGroup("join"))
                remember(home, them)
                onChange()
                "Paired with $who. The two phones now share their rules."
            }
            Pairs.TheyManage -> {
                say(s, k, ownGroup("managed"))
                remember(home, them)
                onChange()
                "Paired. $who can now manage this phone's rules."
            }
            Pairs.WeManage -> {
                say(s, k, me("send"))
                adopt(hear(s, k))
                say(s, k, me("ok"))
                onChange()
                "Paired. You now manage $who from this phone."
            }
        }
    }

    /** The typing side: pairs with the device showing `code` at `ip`. */
    fun join(ip: String, port: Int, code: String): String {
        if (!Regex("[0-9.]+|[0-9a-fA-F:]+").matches(ip)) throw SyncError("bad address")
        val addr = try {
            InetAddress.getByName(ip)
        } catch (e: Exception) {
            throw SyncError("bad address")
        }
        val s = Socket()
        try {
            s.connect(InetSocketAddress(addr, port), 5_000)
        } catch (e: Exception) {
            s.close()
            throw SyncError("couldn't reach the other device")
        }
        return s.use { sock ->
            sock.soTimeout = 20_000
            Wire.withDeadline(sock) { joinOver(sock, code) }
        }
    }

    /** J-PAKE from the typing side, then whatever the showing side asks for. */
    private fun joinOver(s: Socket, code: String): String {
        val p = Wire.participant(Wire.JOIN, Wire.digits(code))
        val first = p.createRound1PayloadToSend()
        p.validateRound1PayloadReceived(Wire.round1(Wire.recv(s, Wire.MAX_HELLO)))
        Wire.send(s, Wire.round1(first))
        val second = p.createRound2PayloadToSend()
        p.validateRound2PayloadReceived(Wire.round2(Wire.recv(s, Wire.MAX_HELLO)))
        Wire.send(s, Wire.round2(second))
        val material = p.calculateKeyingMaterial()
        Wire.send(s, Wire.round3(p.createRound3PayloadToSend(material)))
        try {
            p.validateRound3PayloadReceived(Wire.round3(Wire.recv(s, Wire.MAX_HELLO)), material)
        } catch (e: Exception) {
            return "That code didn't match. Check it and try again."
        }
        val k = Wire.sha256(material.toByteArray())
        say(s, k, me("hello").put("v", Wire.PROTOCOL).put("share", mayShare()))
        val w = hear(s, k)
        val who = nameIn(w)
        return when (w.opt("kind")) {
            "join" -> {
                val events = w.array("events").let { a -> (0 until a.length()).map { Event.fromJson(a.getJSONObject(it)) } }
                synchronized(home) { home.join(w.text("group_id"), w.text("key"), events, Clock.now()) }
                remember(home, w)
                onChange()
                "Paired. The two phones now share their rules."
            }
            "managed" -> {
                adopt(w)
                onChange()
                "Paired. You now manage $who from this phone."
            }
            "send" -> {
                say(s, k, ownGroup("group"))
                remember(home, w)
                if (hear(s, k, Wire.MAX_HELLO).opt("kind") != "ok") return "That didn't work. Try pairing again."
                onChange()
                "Paired. $who can now manage this phone's rules."
            }
            "refused" -> w.text("why")
            // A build from before pairing knew what each phone is for.
            else -> "Update Paladin on the other phone, then pair them again."
        }
    }

    /** The other devices in a group: everyone who has written an event or said hello, with the name they gave,
     *  the name given to them here, and what they're for. */
    fun peers(st: Store = home): JSONArray {
        class Snap(val ids: Set<String>, val names: Map<String, String>, val labels: Map<String, String>, val roles: Map<String, String>, val gid: String)
        val snap = synchronized(st) {
            val me = st.meta.device
            Snap(
                (st.events.map { it.device } + st.meta.peerNames.keys).filter { it != me }.toSortedSet(),
                HashMap(st.meta.peerNames), HashMap(st.meta.labels), HashMap(st.meta.peerRoles), st.meta.groupId ?: "",
            )
        }
        val seen = synchronized(lastSync) { HashMap(lastSync) }
        val out = JSONArray()
        for (id in snap.ids) {
            val ago = seen["${snap.gid}/$id"]?.let { elapsed(it) / 1_000_000_000 }
            out.put(
                JSONObject().put("id", id).put("name", snap.names[id] ?: "Another device").put("label", snap.labels[id] ?: JSONObject.NULL)
                    .put("role", snap.roles[id] ?: JSONObject.NULL).put("ago", ago ?: JSONObject.NULL),
            )
        }
        return out
    }

    /** Gives a device a name on this phone, in the group it's in. False when no group here has it. */
    fun rename(device: String, label: String): Boolean {
        val st = stores().firstOrNull { st -> synchronized(st) { st.meta.device != device && (st.events.any { it.device == device } || st.meta.peerNames.containsKey(device)) } }
            ?: return false
        synchronized(st) { st.label(device, label) }
        return true
    }

    /** Stops managing a child's phone: its copy here goes, and the child's phone keeps its rules. */
    fun unmanage(group: String): Boolean {
        val st = synchronized(kids) { kids.remove(group) } ?: return false
        synchronized(st) { kidsDir?.let { File(it, group).deleteRecursively() } }
        return true
    }

    /** Forgets this phone's own group: it keeps its rules but stops syncing them. */
    fun unpair() {
        synchronized(home) { home.leave() }
    }

    companion object {
        /** Starts listening and beaconing. `onChange` runs after new events arrive from another device. */
        fun start(store: Store, kidsDir: File?, role: () -> String, mayShare: () -> Boolean, report: () -> JSONObject?, onChange: () -> Unit): Engine =
            Engine(store, kidsDir, role, mayShare, onChange, report).also { e ->
                thread(isDaemon = true, name = "paladin-sync") { e.listenSync() }
                thread(isDaemon = true, name = "paladin-beacons") { e.beacons() }
                thread(isDaemon = true, name = "paladin-pair") { e.listenPair() }
            }

        /** An engine that never touches the network, for tests. */
        fun offline(
            store: Store,
            kidsDir: File? = null,
            role: () -> String = { Role.SELF },
            mayShare: () -> Boolean = { true },
            report: () -> JSONObject? = { null },
            onChange: () -> Unit = {},
        ): Engine = Engine(store, kidsDir, role, mayShare, onChange, report)
    }
}
