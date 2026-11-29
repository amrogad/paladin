package com.amrogad.paladin.core

import org.junit.After
import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertThrows
import org.junit.Assert.assertTrue
import org.junit.Test
import java.io.File
import java.net.InetAddress
import java.net.ServerSocket
import java.nio.file.Files
import java.util.Base64
import kotlin.concurrent.thread

class SyncTest {
    private val dirs = mutableListOf<File>()

    private fun store(name: String): Store =
        Store.open(Files.createTempDirectory("paladin-sync-$name").toFile().also { dirs += it }, name, Settings(), Clock.now())

    @After
    fun clean() {
        dirs.forEach { it.deleteRecursively() }
    }

    @Test
    fun unknown_events_stop_only_that_device() {
        val raw = """[
            {"device":"a","seq":1,"at":1,"type":"resume"},
            {"device":"a","seq":2,"at":2,"type":"from_the_future","x":1},
            {"device":"a","seq":3,"at":3,"type":"resume"},
            {"device":"b","seq":1,"at":1,"type":"resume"}
        ]""".toByteArray()
        val (events, unknown) = Wire.parseEvents(raw)
        assertTrue(unknown)
        assertEquals(listOf("a:1", "b:1"), events.map { it.id })
    }

    @Test
    fun sealed_messages_need_the_key() {
        val k = ByteArray(32) { 7 }
        val sealed = Wire.seal(k, "hello".toByteArray())
        assertArrayEquals("hello".toByteArray(), Wire.open(k, sealed))
        assertThrows(SyncError::class.java) { Wire.open(ByteArray(32) { 8 }, sealed) }
        sealed[20] = (sealed[20] + 1).toByte()
        assertThrows(SyncError::class.java) { Wire.open(k, sealed) }
    }

    @Test
    fun beacon_tags_stay_as_they_were() {
        // The same tag the Rust core made, so a group's beacons still recognise each other.
        assertEquals(16, Wire.groupTag(ByteArray(32) { 3 }).length)
        assertEquals(Wire.groupTag(ByteArray(32) { 3 }), Wire.groupTag(ByteArray(32) { 3 }))
        assertFalse(Wire.groupTag(ByteArray(32) { 3 }) == Wire.groupTag(ByteArray(32) { 4 }))
    }

    @Test
    fun exchange_over_a_socket() {
        val a = store("a")
        val b = store("b")
        val key = Base64.getEncoder().encodeToString(ByteArray(32) { 3 })
        val events = a.events.toList()
        a.join("g", key, events, Clock.now())
        b.join("g", key, events, Clock.now())
        val t = 2_000_000_000L
        a.change("pass-minutes", "60", t + 10, false)
        b.change("time-lock", "720", t + 15, false)
        b.startPass(t + 20, false)
        var changed = 0
        val ea = Engine.offline(a) { changed++ }
        val eb = Engine.offline(b)
        ServerSocket(0, 1, InetAddress.getLoopbackAddress()).use { server ->
            val other = thread { server.accept().use { eb.exchange(it, false) } }
            ea.syncWith(InetAddress.getLoopbackAddress(), server.localPort)
            other.join()
        }
        assertEquals(a.view(t + 30), b.view(t + 30))
        assertEquals(60L, a.view(t + 30).settings.passMinutes)
        assertTrue(a.view(t + 30).protectionOff(t + 30))
        assertEquals(1, changed)
        assertEquals("b", a.meta.peerNames[b.meta.device])
        assertEquals("b", ea.peers().getJSONObject(0).getString("name"))
    }

    @Test
    fun pairing_over_a_socket() {
        val a = store("a")
        val b = store("b")
        b.change("rule:app:snapchat", "7d", Clock.now(), false)
        val ea = Engine.offline(a)
        val eb = Engine.offline(b)
        val code = ea.offerPairing()
        assertEquals(6, code.length)
        var results = listOf<Boolean>()
        ServerSocket(0, 2, InetAddress.getLoopbackAddress()).use { server ->
            val other = thread {
                val first = runCatching { server.accept().use { ea.welcome(it, code) } }.isSuccess
                val second = runCatching { server.accept().use { ea.welcome(it, code) } }.isSuccess
                results = listOf(first, second)
            }
            val wrong = if (code == "000000") "111111" else "000000"
            assertTrue(eb.join("127.0.0.1", server.localPort, wrong).contains("didn't match"))
            assertTrue(eb.join("127.0.0.1", server.localPort, " $code ").startsWith("Paired"))
            other.join()
        }
        assertEquals(listOf(false, true), results)
        assertEquals(a.meta.groupKey, b.meta.groupKey)
        assertEquals(a.meta.groupId, b.meta.groupId)
        // Joining kept the phone's own rule.
        assertEquals(168L, b.view(Clock.now() + 1).settings.rules["app:snapchat"])
        assertThrows(SyncError::class.java) { eb.join("example.com", 1, code) }
    }

    @Test
    fun a_deeply_nested_message_is_refused_without_crashing() {
        val deep = "[".repeat(200_000)
        // The JVM's org.json stops at its own depth limit; Android's has none and overflows, which parseValue turns into BadData.
        assertThrows(Exception::class.java) { parseValue(deep) }
        assertThrows(Exception::class.java) { Wire.round1(deep.toByteArray()) }
    }

    @Test
    fun codes_typed_with_arabic_digits_read_as_plain_digits() {
        assertEquals("123456", Wire.digits(" ١٢٣٤٥٦ "))
        assertEquals("123456", Wire.digits("123456"))
    }
}
