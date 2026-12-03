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
            val other = thread { server.accept().use { eb.exchange(it) } }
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

    private fun kids(name: String) = Files.createTempDirectory("paladin-kids-$name").toFile().also { dirs += it }

    /** Pairs `show` (showing the code) with `type` over a local socket; returns both sides' words. */
    private fun pair(show: Engine, type: Engine): Pair<String?, String> {
        val code = show.offerPairing()
        var shown: String? = null
        var typed = ""
        ServerSocket(0, 1, InetAddress.getLoopbackAddress()).use { server ->
            val other = thread { shown = runCatching { server.accept().use { show.welcome(it, code) } }.getOrNull() }
            typed = type.join("127.0.0.1", server.localPort, code)
            other.join()
        }
        return shown to typed
    }

    @Test
    fun what_each_phone_is_for_decides_the_pairing() {
        assertTrue(Pairs.of(Role.SELF, true, Role.SELF, true) is Pairs.Share)
        assertTrue(Pairs.of(Role.SELF, false, Role.SELF, true) is Pairs.No)
        assertTrue(Pairs.of(Role.SELF, true, Role.SELF, false) is Pairs.No)
        assertTrue(Pairs.of(Role.CHILD, false, Role.PARENT, false) is Pairs.TheyManage)
        assertTrue(Pairs.of(Role.SELF, false, Role.CHILD, false) is Pairs.WeManage)
        assertTrue(Pairs.of(Role.CHILD, true, Role.CHILD, true) is Pairs.No)
        assertTrue(Pairs.of(Role.PARENT, true, Role.SELF, true) is Pairs.No)
        assertTrue(Pairs.of(Role.SELF, true, "", true) is Pairs.No)
    }

    @Test
    fun a_parent_who_types_the_code_gets_a_copy_of_the_childs_rules_only() {
        val parent = store("parent")
        val child = store("child")
        parent.change("rule:word:secret", "never", Clock.now(), false)
        child.change("rule:app:tiktok", "never", Clock.now(), false)
        val ep = Engine.offline(parent, kids("p"), { Role.PARENT }, { false })
        val ec = Engine.offline(child, null, { Role.CHILD }, { false })
        val (shown, typed) = pair(ec, ep)
        assertTrue(typed, typed.startsWith("Paired. You now manage child"))
        assertTrue("$shown", shown!!.startsWith("Paired. parent can now manage"))
        val gid = child.meta.groupId!!
        assertEquals(listOf(gid), ep.kidGroups())
        val copy = ep.kid(gid)!!
        // The child's phone kept its own rules, and the parent's never went to it.
        assertEquals(RULE_NEVER, copy.view(Clock.now() + 1).settings.rules["app:tiktok"])
        assertEquals(null, child.view(Clock.now() + 1).settings.rules["word:secret"])
        assertEquals(null, parent.meta.groupKey)
        assertEquals(Role.PARENT, child.meta.peerRoles[copy.meta.device])
        assertEquals(Role.CHILD, copy.meta.peerRoles[child.meta.device])
    }

    @Test
    fun a_child_who_types_the_code_sends_its_rules_and_a_parents_change_reaches_it() {
        val me = store("me")
        val child = store("child")
        val em = Engine.offline(me, kids("m"), { Role.SELF }, { false })
        var changed = 0
        val ec = Engine.offline(child, null, { Role.CHILD }, { false }) { changed++ }
        val (shown, typed) = pair(em, ec)
        assertTrue(typed, typed.startsWith("Paired. me can now manage"))
        assertTrue("$shown", shown!!.startsWith("Paired. You now manage child"))
        val copy = em.kid(child.meta.groupId!!)!!
        // The parent's say-so applies at once, and sync carries it over.
        val t = Clock.now() + 10
        copy.change("site-filter", "off", t, true)
        copy.change("rule:site:example.com", "never", t, true)
        ServerSocket(0, 1, InetAddress.getLoopbackAddress()).use { server ->
            val other = thread { server.accept().use { ec.exchange(it) } }
            em.syncWith(InetAddress.getLoopbackAddress(), server.localPort, copy)
            other.join()
        }
        assertFalse(child.view(t + 1).settings.siteFilter)
        assertEquals(RULE_NEVER, child.view(t + 1).settings.rules["site:example.com"])
        assertTrue(changed > 0)
        // The copy opens again with the engine, and renaming the child's phone stays on this phone.
        assertTrue(em.rename(child.meta.device, "  Omar's phone  "))
        assertEquals("Omar's phone", copy.meta.labels[child.meta.device])
        assertEquals("Omar's phone", em.peers(copy).getJSONObject(0).getString("label"))
        assertEquals(child.meta.name, em.peers(copy).getJSONObject(0).getString("name"))
        assertTrue(em.unmanage(child.meta.groupId!!))
        assertEquals(emptyList<String>(), em.kidGroups())
    }

    @Test
    fun the_copies_open_again_and_sync_finds_the_right_group() {
        val me = store("me2")
        val child = store("child2")
        val dir = kids("m2")
        val em = Engine.offline(me, dir, { Role.SELF }, { false })
        pair(Engine.offline(child, null, { Role.CHILD }, { false }), em)
        val again = Engine.offline(me, dir, { Role.SELF }, { false })
        val gid = child.meta.groupId!!
        assertEquals(listOf(gid), again.kidGroups())
        val ec = Engine.offline(child, null, { Role.CHILD }, { false })
        child.change("rule:word:casino", "never", Clock.now() + 5, true)
        // The child's phone calls; this phone tells the group from the key the first message opens with.
        ServerSocket(0, 1, InetAddress.getLoopbackAddress()).use { server ->
            val other = thread { server.accept().use { again.exchange(it) } }
            ec.syncWith(InetAddress.getLoopbackAddress(), server.localPort)
            other.join()
        }
        assertEquals(RULE_NEVER, again.kid(gid)!!.view(Clock.now() + 6).settings.rules["word:casino"])
    }

    @Test
    fun a_childs_phone_reports_to_the_phone_managing_it_only() {
        val me = store("me3")
        val child = store("child3")
        val em = Engine.offline(me, kids("m3"), { Role.SELF }, { false })
        val report = org.json.JSONObject().put("apps", org.json.JSONArray().put(org.json.JSONObject().put("pkg", "org.example.game").put("label", "Game")))
        val ec = Engine.offline(child, null, { Role.CHILD }, { false }, { report })
        pair(em, ec)
        val gid = child.meta.groupId!!
        assertEquals(null, em.report(gid))
        ServerSocket(0, 1, InetAddress.getLoopbackAddress()).use { server ->
            val other = thread { server.accept().use { em.exchange(it) } }
            ec.syncWith(InetAddress.getLoopbackAddress(), server.localPort)
            other.join()
        }
        val got = em.report(gid)!!
        assertEquals("Game", got.getJSONArray("apps").getJSONObject(0).getString("label"))
        assertTrue(got.getLong("heard") > 0)
        // The child's phone never keeps one from the parent's side.
        assertFalse(java.io.File(dirs.first { it.name.contains("child3") }, "report.json").exists())
    }

    @Test
    fun two_childrens_phones_and_unready_own_phones_dont_pair() {
        val a = store("ca")
        val b = store("cb")
        val (_, typed) = pair(Engine.offline(a, null, { Role.CHILD }, { true }), Engine.offline(b, null, { Role.CHILD }, { true }))
        assertTrue(typed, typed.startsWith("Both phones are set up for a child"))
        assertEquals(null, b.meta.groupKey)
        val c = store("sa")
        val d = store("sb")
        val (_, mine) = pair(Engine.offline(c, null, { Role.SELF }, { true }), Engine.offline(d, null, { Role.SELF }, { false }))
        assertTrue(mine, mine.startsWith("Pairing two of your own phones waits"))
        assertEquals(null, d.meta.groupKey)
        val e = store("pa")
        val (_, parent) = pair(Engine.offline(e, kids("pa"), { Role.PARENT }, { true }), Engine.offline(store("sc"), null, { Role.SELF }, { true }))
        assertTrue(parent, parent.startsWith("A parent's phone pairs with children's phones only"))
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
