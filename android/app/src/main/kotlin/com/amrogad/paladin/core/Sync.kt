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
    /** 2: AES-GCM and J-PAKE. 1 was the Rust core's ChaCha20 and SPAKE2, which this build can't talk to. */
    const val PROTOCOL = 2L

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

/** Wi-Fi sync for one store. Every use of the store takes its lock (`synchronized(store)`). */
class Engine private constructor(private val store: Store, private val onChange: () -> Unit) {
    private class Offer(val name: String, val device: String, val ip: String, val port: Int, val seen: Long)
    private class Pairing(val code: String, val until: Long)

    private val offers = LinkedHashMap<String, Offer>()
    @Volatile private var pairing: Pairing? = null
    /** Wrong codes in the current pairing window. */
    @Volatile private var failures = 0
    private val lastSync = HashMap<String, Long>()
    private val stopped = AtomicBoolean(false)
    /** Sync connections being handled right now. */
    private val busy = AtomicInteger(0)
    private val sockets = mutableListOf<java.io.Closeable>()

    /** Set when another device sent events from a newer Paladin; this one should update. */
    @Volatile var newerPeer = false

    private fun elapsed(since: Long) = System.nanoTime() - since
    private fun ms(n: Long) = n * 1_000_000

    fun stop() {
        stopped.set(true)
        synchronized(sockets) { sockets.forEach { runCatching { it.close() } } }
    }

    private fun key(): ByteArray? {
        val b64 = synchronized(store) { store.meta.groupKey } ?: return null
        return try {
            Base64.getDecoder().decode(b64).takeIf { it.size == 32 }
        } catch (e: IllegalArgumentException) {
            null
        }
    }

    fun paired() = key() != null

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
                        Wire.withDeadline(it) { exchange(it, false) }
                    }
                } catch (e: Throwable) {
                    // Whatever a peer sends, this thread ends quietly; it must never take the guard's process down.
                } finally {
                    busy.decrementAndGet()
                }
            }
        }
    }

    /** Swaps missing events with a peer. Both sides end with the same events. */
    internal fun exchange(s: Socket, first: Boolean): Int {
        val key = key() ?: throw SyncError("not paired")
        val mine = synchronized(store) {
            JSONObject().put("device", store.meta.device).put("have", JSONObject(store.have() as Map<*, *>))
                .put("name", store.meta.name).put("v", Wire.PROTOCOL)
        }.toString().toByteArray()
        val theirs = if (first) {
            Wire.send(s, Wire.seal(key, mine))
            parseObject(String(Wire.open(key, Wire.recv(s, Wire.MAX_HELLO)), Charsets.UTF_8))
        } else {
            parseObject(String(Wire.open(key, Wire.recv(s, Wire.MAX_HELLO)), Charsets.UTF_8)).also { Wire.send(s, Wire.seal(key, mine)) }
        }
        if (theirs.longOr("v", 0) > Wire.PROTOCOL) newerPeer = true
        val device = theirs.text("device")
        if (device == synchronized(store) { store.meta.device }) throw SyncError("that was this device's own message")
        val name = if (theirs.has("name")) theirs.text("name") else ""
        val have = HashMap<String, Long>()
        val h = theirs.obj("have")
        for (k in h.keys()) have[k] = h.unsigned(k)
        val outgoing = synchronized(store) { store.missingFor(have) }
        Wire.send(s, Wire.seal(key, Wire.events(outgoing)))
        val (incoming, unknown) = Wire.parseEvents(Wire.open(key, Wire.recv(s)))
        if (unknown) newerPeer = true
        val added = synchronized(store) {
            val added = store.merge(incoming)
            runCatching { store.rememberPeer(device, name) }
            added
        }
        synchronized(lastSync) { lastSync[device] = System.nanoTime() }
        if (added > 0) onChange()
        return added
    }

    internal fun syncWith(ip: InetAddress, port: Int): Int = Socket().use { s ->
        Wire.withDeadline(s) {
            s.connect(InetSocketAddress(ip, port), 5_000)
            s.soTimeout = 15_000
            exchange(s, true)
        }
    }

    /** Syncs on a thread of its own, one at a time, so a slow peer never holds up the beacons. */
    private val syncing = AtomicBoolean(false)

    private fun syncInBackground(ip: InetAddress, port: Int) {
        if (!syncing.compareAndSet(false, true)) return
        thread(isDaemon = true, name = "paladin-sync-out") {
            try {
                syncWith(ip, port)
            } catch (e: Throwable) {
            } finally {
                syncing.set(false)
            }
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

    private fun myBeacons(showing: Boolean): List<ByteArray> {
        val out = mutableListOf<ByteArray>()
        val (device, name) = synchronized(store) { store.meta.device to store.meta.name }
        key()?.let { out += JSONObject().put("t", "sync").put("tag", Wire.groupTag(it)).put("device", device).put("port", Wire.SYNC_PORT).toString().toByteArray() }
        if (showing) out += JSONObject().put("t", "pair").put("name", name).put("device", device).put("port", Wire.PAIR_PORT).toString().toByteArray()
        return out
    }

    private fun heard(b: JSONObject, ip: InetAddress) {
        val me = synchronized(store) { store.meta.device }
        val device = b.text("device")
        val port = b.unsigned("port", 65535).toInt()
        when (b.text("t")) {
            "sync" -> {
                val key = key() ?: return
                if (device == me || b.text("tag") != Wire.groupTag(key)) return
                val recent = synchronized(lastSync) { lastSync[device]?.let { elapsed(it) < ms(15_000) } ?: false }
                if (!recent) syncInBackground(ip, port)
            }
            "pair" -> {
                if (device == me) return
                val name = b.text("name").let { n -> n.codePoints().limit(40).toArray().let { String(it, 0, it.size) } }
                synchronized(offers) {
                    offers.values.removeAll { elapsed(it.seen) >= ms(10_000) }
                    if (offers.size < Wire.MAX_OFFERS || offers.containsKey(device)) {
                        offers[device] = Offer(name, device, ip.hostAddress ?: "", port, System.nanoTime())
                    }
                }
            }
        }
    }

    /** Devices on this network that are showing a pairing code right now. */
    fun offers(): JSONArray = synchronized(offers) {
        offers.values.removeAll { elapsed(it.seen) >= ms(10_000) }
        JSONArray().also { a -> offers.values.forEach { a.put(JSONObject().put("name", it.name).put("device", it.device).put("ip", it.ip).put("port", it.port)) } }
    }

    /** Shows a code for another device to type in. Makes this device's group if it has none yet. */
    fun offerPairing(): String {
        synchronized(store) {
            if (store.meta.groupKey == null) {
                val key = Base64.getEncoder().encodeToString(Wire.randomBytes(32))
                store.join(randomHex(8), key, store.events.toList(), Clock.now())
            }
        }
        val code = "%06d".format(SecureRandom().nextInt(1_000_000))
        failures = 0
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
                    Wire.withDeadline(it) { welcome(it, code) }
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

    /** The showing side: proves the code with J-PAKE, then hands over the group key and events. */
    internal fun welcome(s: Socket, code: String) {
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
        val welcome = synchronized(store) {
            JSONObject().put("group_id", store.meta.groupId ?: "").put("key", store.meta.groupKey ?: "")
                .put("events", JSONArray().also { a -> store.events.forEach { a.put(it.toJson()) } })
        }
        Wire.send(s, Wire.seal(k, welcome.toString().toByteArray()))
    }

    /** The typing side: joins the group of the device showing `code` at `ip`. */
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
        val welcome = s.use { sock ->
            sock.soTimeout = 20_000
            Wire.withDeadline(sock) { joinOver(sock, code) }
        } ?: return "That code didn't match. Check it and try again."
        val events = welcome.array("events").let { a -> (0 until a.length()).map { Event.fromJson(a.getJSONObject(it)) } }
        synchronized(store) { store.join(welcome.text("group_id"), welcome.text("key"), events, Clock.now()) }
        onChange()
        return "Paired. The two devices now share their rules and passes."
    }

    /** J-PAKE from the typing side. The group's welcome, or null when the code didn't match. */
    private fun joinOver(s: Socket, code: String): JSONObject? {
        val p = Wire.participant(Wire.JOIN, Wire.digits(code))
        val first = p.createRound1PayloadToSend()
        p.validateRound1PayloadReceived(Wire.round1(Wire.recv(s, Wire.MAX_HELLO)))
        Wire.send(s, Wire.round1(first))
        val second = p.createRound2PayloadToSend()
        p.validateRound2PayloadReceived(Wire.round2(Wire.recv(s, Wire.MAX_HELLO)))
        Wire.send(s, Wire.round2(second))
        val material = p.calculateKeyingMaterial()
        Wire.send(s, Wire.round3(p.createRound3PayloadToSend(material)))
        return try {
            p.validateRound3PayloadReceived(Wire.round3(Wire.recv(s, Wire.MAX_HELLO)), material)
            parseObject(String(Wire.open(Wire.sha256(material.toByteArray()), Wire.recv(s)), Charsets.UTF_8))
        } catch (e: Exception) {
            null
        }
    }

    /** The other devices in this group: everyone who has written an event, with the name they gave. */
    fun peers(): JSONArray {
        val (ids, names) = synchronized(store) {
            val me = store.meta.device
            (store.events.map { it.device }.filter { it != me } + store.meta.peerNames.keys).toSortedSet() to HashMap(store.meta.peerNames)
        }
        val seen = synchronized(lastSync) { HashMap(lastSync) }
        val out = JSONArray()
        for (id in ids) {
            val ago = seen[id]?.let { elapsed(it) / 1_000_000_000 }
            out.put(JSONObject().put("name", names[id] ?: "Another device").put("ago", ago ?: JSONObject.NULL))
        }
        return out
    }

    /** Forgets the group: this device keeps its rules but stops syncing. */
    fun unpair() {
        synchronized(store) { store.leave() }
    }

    companion object {
        /** Starts listening and beaconing. `onChange` runs after new events arrive from another device. */
        fun start(store: Store, onChange: () -> Unit): Engine = Engine(store, onChange).also { e ->
            thread(isDaemon = true, name = "paladin-sync") { e.listenSync() }
            thread(isDaemon = true, name = "paladin-beacons") { e.beacons() }
            thread(isDaemon = true, name = "paladin-pair") { e.listenPair() }
        }

        /** An engine that never touches the network, for tests. */
        fun offline(store: Store, onChange: () -> Unit = {}): Engine = Engine(store, onChange)
    }
}
