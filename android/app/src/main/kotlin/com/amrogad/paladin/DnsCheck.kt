package com.amrogad.paladin

import java.io.ByteArrayOutputStream
import java.io.DataInputStream
import java.io.DataOutputStream
import java.net.InetSocketAddress
import java.net.Socket
import java.util.concurrent.atomic.AtomicReference
import javax.net.ssl.SSLSocket
import javax.net.ssl.SSLSocketFactory
import kotlin.random.Random

/**
 * Before a typed DNS becomes the adult filter, Paladin asks it for a few well-known adult sites over DNS over TLS,
 * the way Android's Private DNS will, and asks a DNS that doesn't filter for the same names. A filter answers them
 * with nothing, a blocked address or its own block page; one that gives the real addresses doesn't block adult sites.
 */
object DnsCheck {
    enum class Verdict { BLOCKS, OPEN, UNREACHABLE }

    /** What a DNS said for one name: its response code and the IPv4 addresses it gave. */
    data class Answer(val rcode: Int, val addresses: Set<String>)

    /** Each check asks about a few of these, picked at random, so a DNS can't pass by blocking only the ones it
     *  expects. All of them have been online for years. */
    val ADULT = listOf(
        "pornhub.com", "xvideos.com", "xnxx.com", "xhamster.com", "redtube.com", "youporn.com", "spankbang.com",
        "eporner.com", "tnaflix.com", "beeg.com", "porn.com", "brazzers.com", "txxx.com", "hqporner.com",
        "motherless.com", "stripchat.com", "chaturbate.com", "tube8.com", "porntrex.com", "xnxx.tv",
    )

    /** DNS services that don't filter adult sites, for the real addresses: the first that answers counts. */
    private val UNFILTERED = listOf("dns.google", "one.one.one.one", "dns.quad9.net")

    private const val ASKED = 5

    /** Names answered with the real addresses before a DNS counts as not blocking: one is put down to a filter
     *  that missed a site. */
    private const val OPEN_AT = 2
    private const val TIMEOUT = 5000

    fun check(host: String, names: List<String> = ADULT.shuffled().take(ASKED)): Verdict {
        val typed = ask(host, names)
        if (typed.values.all { it == null }) return Verdict.UNREACHABLE
        var real: Map<String, Answer?> = emptyMap()
        for (u in UNFILTERED) {
            real = ask(u, names)
            if (real.values.any { it != null }) break
        }
        return verdict(typed, real)
    }

    /** [check] on a thread of its own, since Android refuses network calls on the main one. */
    fun checkOffMain(host: String): Verdict {
        val out = AtomicReference(Verdict.UNREACHABLE)
        val t = Thread { out.set(check(host)) }
        t.start()
        t.join(45_000)
        return out.get()
    }

    /** [typed]: what the typed DNS said for each name; [real]: what one that doesn't filter said. */
    fun verdict(typed: Map<String, Answer?>, real: Map<String, Answer?>): Verdict {
        if (typed.values.all { it == null }) return Verdict.UNREACHABLE
        var open = 0
        var compared = 0
        for ((name, t) in typed) {
            if (t == null) continue
            val shown = t.addresses.filterNot(::blockedAddress)
            if (shown.isEmpty()) {
                compared++
                continue
            }
            // A different address is the filter's block page; with nothing to compare against, it can't be told.
            val r = real[name]?.addresses
            if (r.isNullOrEmpty()) continue
            compared++
            if (shown.any { it in r }) open++
        }
        return when {
            open >= OPEN_AT -> Verdict.OPEN
            compared == 0 -> Verdict.UNREACHABLE
            else -> Verdict.BLOCKS
        }
    }

    /** Addresses no public site has: what filters answer instead of a real one. */
    fun blockedAddress(ip: String): Boolean {
        val p = ip.split('.').map { it.toIntOrNull() ?: return true }
        if (p.size != 4) return true
        val (a, b) = p
        return a == 0 || a == 10 || a == 127 || (a == 169 && b == 254) || (a == 172 && b in 16..31) ||
            (a == 192 && b == 168) || (a == 100 && b in 64..127)
    }

    /** Asks [server] over DNS over TLS for each name's IPv4 addresses, on one connection; null for a name it didn't
     *  answer. The certificate must match the name, as Android's Private DNS requires. */
    fun ask(server: String, names: List<String>): Map<String, Answer?> {
        val out = LinkedHashMap<String, Answer?>()
        names.forEach { out[it] = null }
        try {
            Socket().use { plain ->
                plain.connect(InetSocketAddress(server, 853), TIMEOUT)
                plain.soTimeout = TIMEOUT
                val tls = (SSLSocketFactory.getDefault() as SSLSocketFactory).createSocket(plain, server, 853, true) as SSLSocket
                tls.use { s ->
                    s.sslParameters = s.sslParameters.apply { endpointIdentificationAlgorithm = "HTTPS" }
                    s.startHandshake()
                    val output = DataOutputStream(s.outputStream)
                    val input = DataInputStream(s.inputStream)
                    for (name in names) {
                        val id = Random.nextInt(0, 0x10000)
                        val q = query(id, name)
                        output.writeShort(q.size)
                        output.write(q)
                        output.flush()
                        val reply = ByteArray(input.readUnsignedShort())
                        input.readFully(reply)
                        out[name] = parse(reply, id)
                    }
                }
            }
        } catch (e: Exception) {
            // Unreachable, a certificate that doesn't match, or it stopped answering: the names left stay null.
        }
        return out
    }

    /** A DNS question for [name]'s IPv4 addresses, recursion wanted. */
    fun query(id: Int, name: String): ByteArray {
        val b = ByteArrayOutputStream()
        fun short(v: Int) {
            b.write(v shr 8 and 0xff)
            b.write(v and 0xff)
        }
        short(id)
        short(0x0100)
        short(1)
        short(0)
        short(0)
        short(0)
        for (label in name.trimEnd('.').split('.')) {
            val bytes = label.toByteArray(Charsets.US_ASCII)
            b.write(bytes.size)
            b.write(bytes)
        }
        b.write(0)
        short(1)
        short(1)
        return b.toByteArray()
    }

    /** The IPv4 addresses in a reply to the question numbered [id]; null when it isn't one. */
    fun parse(m: ByteArray, id: Int): Answer? {
        fun u16(i: Int) = (m[i].toInt() and 0xff shl 8) or (m[i + 1].toInt() and 0xff)
        return try {
            if (u16(0) != id || u16(2) and 0x8000 == 0) return null
            val rcode = u16(2) and 0xf
            var i = 12
            fun skipName() {
                while (true) {
                    val len = m[i].toInt() and 0xff
                    when {
                        len == 0 -> {
                            i++
                            return
                        }
                        len and 0xc0 == 0xc0 -> {
                            i += 2
                            return
                        }
                        else -> i += len + 1
                    }
                }
            }
            repeat(u16(4)) {
                skipName()
                i += 4
            }
            val addresses = HashSet<String>()
            repeat(u16(6)) {
                skipName()
                val type = u16(i)
                val size = u16(i + 8)
                i += 10
                if (type == 1 && size == 4) addresses += (0 until 4).joinToString(".") { (m[i + it].toInt() and 0xff).toString() }
                i += size
            }
            Answer(rcode, addresses)
        } catch (e: IndexOutOfBoundsException) {
            null
        }
    }
}
