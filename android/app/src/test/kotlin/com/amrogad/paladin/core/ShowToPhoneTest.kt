package com.amrogad.paladin.core

import org.junit.Assume.assumeTrue
import org.junit.Test
import org.json.JSONObject
import java.net.DatagramPacket
import java.net.DatagramSocket
import java.net.InetAddress
import java.net.ServerSocket
import java.nio.file.Files
import kotlin.concurrent.thread

/** Shows a pairing code to a real phone or emulator, so its own Pair button can be tested end to end.
 *  Skipped unless PALADIN_SHOW is "port code beacon-port": this listens on `port`, sends pair beacons to
 *  127.0.0.1:`beacon-port` (for an emulator, `adb emu redir add udp:<beacon-port>:48761`), and welcomes one joiner. */
class ShowToPhoneTest {
    @Test
    fun a_phone_joins_through_its_own_pair_button() {
        val args = System.getenv("PALADIN_SHOW")?.split(" ")
        assumeTrue(args != null && args.size == 3)
        val (port, code, beaconPort) = Triple(args!![0].toInt(), args[1], args[2].toInt())
        val dir = Files.createTempDirectory("paladin-show").toFile()
        try {
            val store = Store.open(dir, "Test phone", Settings(), Clock.now())
            val engine = Engine.offline(store)
            engine.offerPairing()
            var done = false
            val beacon = JSONObject().put("t", "pair").put("name", "Test phone").put("device", store.meta.device).put("port", port)
                .toString().toByteArray()
            val beacons = thread(isDaemon = true) {
                DatagramSocket().use { u ->
                    while (!done) {
                        u.send(DatagramPacket(beacon, beacon.size, InetAddress.getLoopbackAddress(), beaconPort))
                        Thread.sleep(1_000)
                    }
                }
            }
            ServerSocket(port).use { server ->
                server.soTimeout = 300_000
                server.accept().use { engine.welcome(it, code) }
            }
            done = true
            beacons.join()
            println("welcomed a phone")
        } finally {
            dir.deleteRecursively()
        }
    }
}
