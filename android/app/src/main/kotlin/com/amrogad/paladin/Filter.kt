package com.amrogad.paladin

import android.content.Context
import android.content.Intent
import android.net.VpnService
import android.os.ParcelFileDescriptor
import android.util.Log
import java.io.FileInputStream
import java.io.FileOutputStream
import java.net.DatagramPacket
import java.net.DatagramSocket
import java.net.InetAddress
import java.util.concurrent.Executors

/**
 * The Standard tier's site filter (phones where Paladin isn't device owner): a VPN that carries only DNS.
 * Every lookup goes to a family DNS service that answers adult sites with nothing; all other traffic goes
 * out as usual, untouched and unread. Nothing about the lookups is kept.
 */
class Filter : VpnService() {
    private var tun: ParcelFileDescriptor? = null
    @Volatile private var running = false
    private val pool = Executors.newFixedThreadPool(4)

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == STOP) {
            stopFilter()
            stopSelf()
            return START_NOT_STICKY
        }
        if (!running) startFilter()
        return START_STICKY
    }

    private fun startFilter() {
        val b = Builder()
            .setSession("Paladin")
            .addAddress(TUN_ADDRESS, 32)
            .addDnsServer(DNS_ADDRESS)
            .addRoute(DNS_ADDRESS, 32)
            .setBlocking(true)
        // Paladin's own lookups (to the family DNS itself) mustn't loop back into the filter.
        try {
            b.addDisallowedApplication(packageName)
        } catch (e: Exception) {
        }
        tun = b.establish() ?: return
        running = true
        filtering = true
        Thread({ loop() }, "dns-filter").start()
        Log.i(Guard.TAG, "standard filter on")
    }

    private fun stopFilter() {
        running = false
        filtering = false
        try {
            tun?.close()
        } catch (e: Exception) {
        }
        tun = null
    }

    override fun onRevoke() {
        // Another VPN took over, or it was switched off in Settings: the status says so.
        stopFilter()
        super.onRevoke()
    }

    override fun onDestroy() {
        stopFilter()
        pool.shutdownNow()
        super.onDestroy()
    }

    private fun loop() {
        val fd = tun ?: return
        val input = FileInputStream(fd.fileDescriptor)
        val output = FileOutputStream(fd.fileDescriptor)
        val buf = ByteArray(32767)
        while (running) {
            val n = try {
                input.read(buf)
            } catch (e: Exception) {
                break
            }
            if (n <= 0) continue
            val query = Packet.dnsQuery(buf, n) ?: continue
            pool.execute {
                val answer = ask(query.payload) ?: return@execute
                val reply = Packet.reply(query, answer)
                synchronized(output) {
                    try {
                        output.write(reply)
                    } catch (e: Exception) {
                    }
                }
            }
        }
    }

    /** Asks the family DNS (the backup if the first doesn't answer). */
    private fun ask(payload: ByteArray): ByteArray? {
        for (server in UPSTREAM) {
            try {
                DatagramSocket().use { s ->
                    protect(s)
                    s.soTimeout = 3000
                    s.send(DatagramPacket(payload, payload.size, InetAddress.getByName(server), 53))
                    val back = ByteArray(4096)
                    val p = DatagramPacket(back, back.size)
                    s.receive(p)
                    return back.copyOf(p.length)
                }
            } catch (e: Exception) {
                continue
            }
        }
        return null
    }

    companion object {
        const val STOP = "com.amrogad.paladin.STOP_FILTER"
        private const val TUN_ADDRESS = "10.111.222.1"
        private const val DNS_ADDRESS = "10.111.222.2"
        /** Cloudflare's family DNS, then AdGuard's: both answer adult sites with nothing. */
        private val UPSTREAM = listOf("1.1.1.3", "94.140.14.15", "1.0.0.3")
        @Volatile var filtering = false

        /** Null when the filter may start now; otherwise the consent screen Android has to show first. */
        fun consent(c: Context): Intent? = prepare(c)

        fun start(c: Context) {
            if (prepare(c) != null) return
            c.startService(Intent(c, Filter::class.java))
        }

        fun stop(c: Context) {
            c.startService(Intent(c, Filter::class.java).setAction(STOP))
        }
    }
}

/** Just enough IPv4 and UDP to answer DNS questions sent into the filter. */
object Packet {
    class Query(val src: ByteArray, val dst: ByteArray, val srcPort: Int, val dstPort: Int, val payload: ByteArray)

    private fun u16(b: ByteArray, i: Int) = ((b[i].toInt() and 0xff) shl 8) or (b[i + 1].toInt() and 0xff)

    fun dnsQuery(b: ByteArray, n: Int): Query? {
        if (n < 28 || (b[0].toInt() shr 4) != 4) return null
        val ihl = (b[0].toInt() and 0x0f) * 4
        if (b[9].toInt() != 17 || n < ihl + 8) return null
        val dstPort = u16(b, ihl + 2)
        if (dstPort != 53) return null
        val udpLen = u16(b, ihl + 4)
        if (udpLen < 8 || ihl + udpLen > n) return null
        return Query(b.copyOfRange(12, 16), b.copyOfRange(16, 20), u16(b, ihl), dstPort, b.copyOfRange(ihl + 8, ihl + udpLen))
    }

    private fun checksum(b: ByteArray, from: Int, len: Int, start: Long = 0): Int {
        var sum = start
        var i = from
        while (i + 1 < from + len) {
            sum += u16(b, i)
            i += 2
        }
        if (i < from + len) sum += (b[i].toInt() and 0xff) shl 8
        while (sum shr 16 != 0L) sum = (sum and 0xffffL) + (sum shr 16)
        return (sum.inv() and 0xffffL).toInt()
    }

    /** The answer, from the DNS address back to the app that asked. */
    fun reply(q: Query, answer: ByteArray): ByteArray {
        val total = 20 + 8 + answer.size
        val p = ByteArray(total)
        p[0] = 0x45
        p[2] = (total shr 8).toByte(); p[3] = total.toByte()
        p[8] = 64
        p[9] = 17
        System.arraycopy(q.dst, 0, p, 12, 4)
        System.arraycopy(q.src, 0, p, 16, 4)
        val ip = checksum(p, 0, 20)
        p[10] = (ip shr 8).toByte(); p[11] = ip.toByte()
        p[20] = (q.dstPort shr 8).toByte(); p[21] = q.dstPort.toByte()
        p[22] = (q.srcPort shr 8).toByte(); p[23] = q.srcPort.toByte()
        val udpLen = 8 + answer.size
        p[24] = (udpLen shr 8).toByte(); p[25] = udpLen.toByte()
        System.arraycopy(answer, 0, p, 28, answer.size)
        // UDP checksum over the pseudo-header (addresses, protocol, length) and the datagram.
        var pseudo = 0L
        pseudo += u16(p, 12) + u16(p, 14) + u16(p, 16) + u16(p, 18) + 17 + udpLen
        val udp = checksum(p, 20, udpLen, pseudo).let { if (it == 0) 0xffff else it }
        p[26] = (udp shr 8).toByte(); p[27] = udp.toByte()
        return p
    }
}
