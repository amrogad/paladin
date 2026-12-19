package com.amrogad.paladin.core

import org.json.JSONObject
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import java.io.File
import java.nio.file.Files

class StoreTest {
    private val dirs = mutableListOf<File>()

    private fun temp(name: String): File = Files.createTempDirectory("paladin-core-$name").toFile().also { dirs += it }

    @After
    fun clean() {
        dirs.forEach { it.deleteRecursively() }
    }

    private fun open(dir: File, name: String, s: Settings = Settings()) = Store.open(dir, name, s, Clock.now())

    /** A moment after the genesis event (written at the real time when a store opens). */
    private fun t(x: Long) = 2_000_000_000L + x

    @Test
    fun a_childs_apps_and_new_app_blocking_are_shared_settings() {
        val s = open(temp("apps"), "kid", Settings(delayMinutes = 60))
        // Stricter: at once.
        assertEquals("org.example.chat is protected.", s.change("protect:org.example.chat", "on", t(10), false))
        assertTrue(s.view(t(10)).settings.protect.contains("org.example.chat"))
        // Looser without a parent's say-so: waits the lock.
        assertTrue(s.change("allow:org.example.game", "on", t(20), false).contains("waits"))
        assertFalse(s.view(t(30)).settings.allow.contains("org.example.game"))
        assertTrue(s.view(t(20 + 3600)).settings.allow.contains("org.example.game"))
        // A parent: at once.
        s.change("block-installs", "off", t(4000), true)
        assertFalse(s.view(t(4000)).settings.blockInstalls)
        s.change("protect:org.example.chat", "off", t(4001), true)
        assertFalse(s.view(t(4001)).settings.protect.contains("org.example.chat"))
        assertTrue(s.ruleLoosens("allow:org.example.x", "on", t(4002)))
        assertFalse(s.ruleLoosens("block-installs", "on", t(4002)))
        assertTrue(s.ruleLoosens("site-filter", "off", t(4002)))
        assertTrue(s.change("protect:not a package", "on", t(4003), true).startsWith("Unknown setting"))
    }

    @Test
    fun the_new_settings_stay_out_of_the_json_until_used() {
        val plain = Settings().toJson()
        assertFalse(plain.has("block_installs") || plain.has("protect") || plain.has("allow"))
        val used = Settings(blockInstalls = false).also { it.protect += "a.b"; it.allow += "c.d" }
        val back = Settings.fromJson(JSONObject(used.toJson().toString()))
        assertEquals(used, back)
        assertEquals(Settings(), Settings.fromJson(JSONObject(plain.toString())).also { it.weekDay = Settings().weekDay; it.weekHour = Settings().weekHour })
    }

    @Test
    fun the_time_lock_counts_in_minutes_and_can_be_instant() {
        val s = open(temp("minutes"), "pc", Settings(delayMinutes = 30))
        s.change("passes-per-week", "5", t(100), false)
        assertEquals(4L, s.view(t(100 + 29 * 60)).settings.passesPerWeek)
        assertEquals(5L, s.view(t(100 + 30 * 60)).settings.passesPerWeek)
        // Lowering the lock to instant is itself a loosening, so it waits the 30 minutes first.
        assertTrue(s.change("time-lock", "0", t(4000), false).contains("by itself"))
        assertEquals(0L, s.view(t(4000 + 30 * 60)).settings.delayMinutes)
        s.change("passes-per-week", "6", t(9000), false)
        assertEquals(6L, s.view(t(9000)).settings.passesPerWeek)
        // Older callers still give the lock in hours.
        s.change("delay-hours", "2", t(9100), false)
        assertEquals(120L, s.view(t(9100)).settings.delayMinutes)
    }

    @Test
    fun a_second_pass_change_counts_the_waiting_one() {
        val s = open(temp("ceiling"), "pc")
        // 6 x 120 = 12 h is fine alone; 6 x 180 would break the ceiling once both apply.
        assertTrue(s.change("passes-per-week", "6", t(100), false).contains("by itself"))
        assertTrue(s.change("pass-minutes", "180", t(110), false).startsWith("Passes can add up"))
    }

    @Test
    fun keeping_a_rule_through_passes_is_instant_and_letting_go_waits_the_lock() {
        val s = open(temp("keep"), "phone")
        assertEquals("There's no rule for Snapchat.", s.change("keep:app:snapchat", "on", t(100), false))
        s.change("rule:app:snapchat", "7d", t(100), false)
        assertEquals("Snapchat is now blocked in passes too.", s.change("keep:app:snapchat", "on", t(110), false))
        assertTrue("app:snapchat" in s.view(t(111)).settings.keep)
        assertFalse(s.ruleLoosens("keep:app:snapchat", "on", t(111)))
        assertTrue(s.ruleLoosens("keep:app:snapchat", "off", t(111)))
        val said = s.change("keep:app:snapchat", "off", t(120), false)
        assertTrue(said, said.startsWith("Letting passes lift your Snapchat rule waits 2 hours"))
        assertTrue(s.change("keep:app:snapchat", "off", t(130), false).startsWith("Already waiting"))
        val v = s.view(t(120 + 3600))
        assertTrue("app:snapchat" in v.settings.keep)
        assertEquals("passes lift the rule for the app Snapchat", v.requests[0].what)
        assertFalse("app:snapchat" in s.view(t(120 + 2 * 3600)).settings.keep)
        // A parent's PIN lets go at once.
        s.change("keep:app:snapchat", "on", t(200 * 3600), false)
        s.change("keep:app:snapchat", "off", t(200 * 3600 + 1), true)
        assertFalse("app:snapchat" in s.view(t(200 * 3600 + 2)).settings.keep)
    }

    @Test
    fun rules_tighten_now_and_loosen_after_the_time_lock() {
        val s = open(temp("rules"), "phone")
        assertEquals("Snapchat now waits 7 days to unblock.", s.change("rule:app:snapchat", "7d", t(100), false))
        assertEquals(168L, s.view(t(101)).settings.rules["app:snapchat"])
        assertTrue(s.change("rule:app:snapchat", "never", t(110), false).contains("never unblocks"))
        val said = s.change("rule:app:snapchat", "off", t(120), false)
        // Nothing waits longer than the time lock, a never rule included.
        assertTrue(said, said.startsWith("Removing your Snapchat rule waits 2 hours."))
        assertTrue(s.change("rule:app:snapchat", "off", t(130), false).startsWith("Already waiting"))
        assertNull(s.view(t(120) + 2 * 3600).settings.rules["app:snapchat"])
    }

    @Test
    fun a_parent_removes_a_rule_at_once_and_odd_rules_are_refused() {
        val s = open(temp("rules-parent"), "phone")
        s.change("rule:site:example.com", "24", t(100), false)
        assertEquals("Your example.com rule is removed.", s.change("rule:site:example.com", "off", t(110), true))
        assertTrue(s.view(t(111)).settings.rules.isEmpty())
        assertTrue(s.change("rule:game:x", "24", t(120), false).startsWith("A rule is"))
        assertTrue(s.change("rule:app:snapchat", "40d", t(120), false).contains("isn't a wait"))
        assertEquals("There's no rule for that.", s.change("rule:app:snapchat", "off", t(120), false))
    }

    @Test
    fun the_phone_asks_the_core_whether_a_rule_change_loosens() {
        val s = open(temp("rules-loosens"), "phone")
        s.change("rule:site:example.com", "7d", t(100), false)
        assertFalse(s.ruleLoosens("rule:site:example.com", "never", t(110)))
        assertTrue(s.ruleLoosens("rule:site:www.Example.com", "remove", t(110)))
        assertTrue(s.ruleLoosens("rule:site:example.com", "none", t(110)))
        assertTrue(s.ruleLoosens("rule:site:example.com", "1", t(110)))
        assertTrue(s.ruleLoosens("rule:site:example.com", "junk", t(110)))
    }

    @Test
    fun joining_keeps_this_devices_rules() {
        val a = open(temp("ja"), "pc")
        val b = open(temp("jb"), "phone")
        b.change("rule:app:snapchat", "7d", Clock.now(), false)
        b.join("g", "k", a.events.toList(), Clock.now())
        assertEquals(168L, b.view(Clock.now() + 1).settings.rules["app:snapchat"])
        a.merge(b.missingFor(a.have()))
        assertEquals(168L, a.view(Clock.now() + 1).settings.rules["app:snapchat"])
    }

    @Test
    fun survives_a_restart() {
        val dir = temp("restart")
        val s = open(dir, "pc")
        s.change("passes-per-week", "2", t(100), false)
        val device = s.meta.device
        val again = open(dir, "pc")
        assertEquals(device, again.meta.device)
        assertEquals(2L, again.view(t(200)).settings.passesPerWeek)
    }

    @Test
    fun moving_the_week_reset_waits_unless_a_parent_says_so() {
        val s = open(temp("week"), "phone", Settings(delayMinutes = 24 * 60))
        assertEquals(Clock.MONDAY_0, s.view(t(0)).settings.week())
        val reply = s.change("week-start", "sat 8", t(0), false)
        assertTrue(reply, reply.contains("Saturday 08:00"))
        assertEquals(Clock.MONDAY_0, s.view(t(10)).settings.week())
        assertEquals(Clock.SATURDAY_8, s.view(t(25 * 3600)).settings.week())
        s.change("week-start", "wed 20", t(26 * 3600), true)
        assertEquals(WeekStart(3, 20), s.view(t(26 * 3600)).settings.week())
        assertTrue(s.change("week-start", "someday", t(27 * 3600), true).contains("isn't a time"))
    }

    @Test
    fun two_devices_end_up_the_same() {
        val day = Settings(delayMinutes = 24 * 60)
        val a = open(temp("a"), "pc", day)
        val b = open(temp("b"), "phone", day.copy())
        b.join("g", "k", a.events.toList(), Clock.now())
        a.change("pass-minutes", "60", t(10), false)
        b.startPass(t(20), false)
        b.change("delay-hours", "1", t(30), false)
        val forB = a.missingFor(b.have())
        val forA = b.missingFor(a.have())
        a.merge(forA)
        b.merge(forB)
        assertEquals(a.view(t(40)), b.view(t(40)))
        assertEquals(60L, a.view(t(40)).settings.passMinutes)
        assertEquals(1, a.view(t(40)).requests.size)
        assertTrue(a.view(t(40)).protectionOff(t(40)))
    }

    @Test
    fun passes_need_a_real_time_lock() {
        val s = open(temp("starter"), "pc")
        assertTrue(s.startPass(t(10), false).startsWith("Passes come with"))
        assertFalse(s.view(t(11)).protectionOff(t(11)))
        s.change("delay-hours", "12", t(20), false)
        assertTrue(s.startPass(t(30), false).startsWith("Pass started"))
    }

    @Test
    fun a_ready_pause_lapses_after_a_day() {
        val day = 24 * 3600L
        val s = open(temp("lapse"), "pc", Settings(delayMinutes = 24 * 60))
        s.askPause(t(0), false)
        val short = s.view(t(10)).requests[0].short
        assertTrue(short, short[0] in 'g'..'z')
        assertEquals(1, s.view(t(2 * day)).requests.size)
        assertTrue(s.view(t(2 * day + 1)).requests.isEmpty())
        assertNull(s.go(short, t(2 * day + 1)))
        assertFalse(s.view(t(2 * day + 2)).paused)
    }

    @Test
    fun joining_keeps_the_stricter_rules_and_waiting_requests() {
        val phone = open(temp("join-phone"), "phone", Settings(delayMinutes = 48 * 60, passesPerWeek = 2))
        phone.change("pass-minutes", "180", Clock.now(), false)
        val pc = open(temp("join-pc"), "pc", Settings(delayMinutes = 24 * 60))
        phone.join("g", "k", pc.events.toList(), Clock.now())
        val v = phone.view(Clock.now())
        assertEquals(48 * 60L, v.settings.delayMinutes)
        assertEquals(2L, v.settings.passesPerWeek)
        assertEquals(1, v.requests.size)
    }

    @Test
    fun a_cut_last_line_is_dropped_and_ids_stay_unique() {
        val dir = temp("cut")
        val s = open(dir, "pc")
        s.change("passes-per-week", "2", t(1), false)
        val device = s.meta.device
        File(dir, "events.jsonl").appendText("""{"device":"x","seq":9,"at":5,"ty""")
        val meta = JSONObject(File(dir, "meta.json").readText()).put("seq", 0)
        File(dir, "meta.json").writeText(meta.toString())
        val again = open(dir, "pc")
        assertEquals(device, again.meta.device)
        assertEquals(3L, again.append(Kind.Resume, t(2)).seq)
        assertEquals(3, File(dir, "events.jsonl").readText().lines().count { it.isNotEmpty() })
    }

    @Test
    fun a_damaged_meta_file_keeps_the_pairing() {
        val dir = temp("meta")
        val s = open(dir, "pc")
        s.meta.groupKey = "k"
        s.saveMeta()
        val device = s.meta.device
        File(dir, "meta.json").writeText("{ broken")
        val again = open(dir, "pc")
        assertEquals(device, again.meta.device)
        assertEquals("k", again.meta.groupKey)
    }

    @Test
    fun a_meta_file_with_no_copy_is_kept_aside_and_a_new_device_starts() {
        val dir = temp("meta-gone")
        File(dir, "meta.json").writeText("{ broken")
        val s = open(dir, "pc")
        assertEquals("{ broken", File(dir, "meta.json.bad").readText())
        assertEquals(12, s.meta.device.length)
    }

    @Test
    fun a_clock_set_back_cant_date_a_request_before_known_history() {
        val s = open(temp("floor"), "phone")
        s.append(Kind.Resume, t(1000))
        assertEquals(t(1000), s.append(Kind.PauseAsk(t(10)), t(5)).at)
    }

    @Test
    fun a_parent_can_loosen_at_once() {
        val s = open(temp("parent"), "phone")
        s.change("site-filter", "off", t(10), true)
        assertFalse(s.view(t(11)).settings.siteFilter)
    }

    @Test
    fun asking_again_keeps_the_clock() {
        val s = open(temp("again"), "pc")
        s.change("pass-minutes", "180", t(10), false)
        assertTrue(s.change("pass-minutes", "180", t(500), false).startsWith("Already waiting"))
        assertEquals(1, s.view(t(600)).requests.size)
    }

    @Test
    fun a_line_that_isnt_utf8_drops_only_itself() {
        val dir = temp("bytes")
        val s = open(dir, "pc")
        s.change("passes-per-week", "2", t(1), false)
        val f = File(dir, "events.jsonl")
        f.appendBytes(byteArrayOf(0xff.toByte(), 0xfe.toByte(), '\n'.code.toByte()))
        val again = open(dir, "pc")
        assertEquals(2, again.events.size)
        assertEquals(2L, again.view(t(2)).settings.passesPerWeek)
    }

    @Test
    fun a_rules_file_with_nothing_readable_is_never_started_over() {
        val dir = temp("unreadable")
        val s = open(dir, "pc")
        s.change("passes-per-week", "2", t(1), false)
        val f = File(dir, "events.jsonl")
        val junk = listOf("garbage", "more garbage", "").joinToString("\n")
        f.writeText(junk)
        try {
            open(dir, "pc")
            throw AssertionError("opened")
        } catch (e: BadData) {
        }
        assertEquals(junk, f.readText())
        // An empty file, or only a half-written first event, is a new store, as before.
        f.writeText("")
        assertEquals(1, open(dir, "pc").events.size)
        f.writeText("{\"device\":\"x\",\"se")
        assertEquals(1, open(dir, "pc").events.size)
    }

    @Test
    fun a_line_that_doesnt_read_is_kept_aside() {
        val dir = temp("aside")
        val s = open(dir, "pc")
        s.change("passes-per-week", "2", t(1), false)
        val f = File(dir, "events.jsonl")
        val lines = f.readText().lines().filter { it.isNotEmpty() }
        val broken = """{"broken": tru"""
        f.writeText(listOf(lines[0], broken, lines[1], "").joinToString("\n"))
        val again = open(dir, "pc")
        assertEquals(2, again.events.size)
        assertEquals(broken + "\n", File(dir, "events.bad").readText())
    }
}
