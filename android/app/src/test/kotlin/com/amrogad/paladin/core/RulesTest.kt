package com.amrogad.paladin.core

import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import java.time.OffsetDateTime

class RulesTest {
    private val h = 3600L

    private fun ev(device: String, seq: Long, at: Long, kind: Kind) = Event(device, seq, at, kind)

    private fun genesis() = ev("a", 1, 0, Kind.Genesis(Settings(weekDay = 6, weekHour = 8)))

    private fun utc(s: String) = OffsetDateTime.parse(s).toEpochSecond()

    @Test
    fun week_starts_read_from_words() {
        assertEquals(152L, Words.parseWeekStart("sat 8"))
        assertEquals(152L, Words.parseWeekStart("Saturday 08:00"))
        assertEquals(24L, Words.parseWeekStart("1 0"))
        assertEquals(152L, Words.parseWeekStart("152"))
        assertNull(Words.parseWeekStart("su 8"))
        assertNull(Words.parseWeekStart("sat 24"))
        assertEquals("Saturday 08:00", Key.WeekStart.show(152))
    }

    @Test
    fun stricter_applies_looser_ignored() {
        val es = listOf(genesis(), ev("a", 2, 10, Kind.Set("passes-per-week", 2)), ev("b", 1, 20, Kind.Set("passes-per-week", 3)))
        assertEquals(2L, fold(es, 100).settings.passesPerWeek)
    }

    @Test
    fun looser_waits_and_cancel_stops_it() {
        val es = mutableListOf(genesis(), ev("a", 2, 10, Kind.Loosen("pass-minutes", 180, 10 + 2 * h)))
        assertEquals(120L, fold(es, 9 + 2 * h).settings.passMinutes)
        assertEquals(1, fold(es, 9 + 2 * h).requests.size)
        assertEquals(180L, fold(es, 10 + 2 * h).settings.passMinutes)
        es += ev("b", 1, 50, Kind.Cancel("a:2"))
        assertEquals(120L, fold(es, 200 * h).settings.passMinutes)
    }

    @Test
    fun a_short_wait_asked_before_hearing_of_a_longer_lock_still_waits_the_longer_one() {
        val es = listOf(
            genesis(),
            ev("a", 2, 100, Kind.Set("delay-hours", 48)),
            // The phone hadn't synced yet and asked with the old 2-hour wait.
            ev("b", 1, 200, Kind.Loosen("pass-minutes", 180, 200 + 2 * h)),
        )
        assertEquals(120L, fold(es, 200 + 3 * h).settings.passMinutes)
        assertEquals(180L, fold(es, 200 + 48 * h).settings.passMinutes)
    }

    @Test
    fun setting_a_clock_back_does_not_make_a_request_ready() {
        val es = listOf(
            genesis(),
            ev("b", 1, 1_000_000, Kind.Pass("w", 0)),
            // Clock set back two days, then a loosening asked "two days ago".
            ev("b", 2, 1_000_000 - 48 * h, Kind.Loosen("pass-minutes", 180, 1_000_000 - 46 * h)),
        )
        assertEquals(120L, fold(es, 1_000_000 + h).settings.passMinutes)
        assertEquals(180L, fold(es, 1_000_000 + 2 * h).settings.passMinutes)
    }

    @Test
    fun stricter_value_replaces_a_waiting_looser_one() {
        val es = listOf(genesis(), ev("a", 2, 10, Kind.Loosen("passes-per-week", 6, 10 + 2 * h)), ev("a", 3, 20, Kind.Set("passes-per-week", 3)))
        val v = fold(es, 200 * h)
        assertEquals(3L, v.settings.passesPerWeek)
        assertTrue(v.requests.isEmpty())
    }

    @Test
    fun same_result_whatever_the_arrival_order() {
        val a = listOf(
            genesis(),
            ev("a", 2, 10, Kind.Pass("w1", 500)),
            ev("b", 1, 30, Kind.Resume),
            ev("b", 2, 40, Kind.Set("delay-hours", 48)),
        )
        assertEquals(fold(a, 1000), fold(a.reversed(), 1000))
        assertEquals(30L, fold(a, 35).passUntil)
    }

    @Test
    fun pause_needs_a_ready_request() {
        val es = listOf(genesis(), ev("a", 2, 10, Kind.PauseAsk(10 + 2 * h)), ev("a", 3, 50, Kind.Pause("a:2")))
        assertFalse(fold(es, 60).paused)
        val es2 = es.toMutableList()
        es2 += ev("a", 4, 20 + 2 * h, Kind.Pause("a:2"))
        assertTrue(fold(es2, 30 + 2 * h).paused)
        es2 += ev("a", 5, 40 + 2 * h, Kind.Resume)
        assertFalse(fold(es2, 50 + 2 * h).paused)
    }

    @Test
    fun a_parent_pause_applies_at_once() {
        val es = listOf(genesis(), ev("a", 2, 10, Kind.PauseAsk(10)), ev("a", 3, 10, Kind.Pause("a:2")))
        assertTrue(fold(es, 11).paused)
    }

    @Test
    fun raising_the_lock_slows_what_is_waiting() {
        val es = listOf(genesis(), ev("a", 2, 10, Kind.Loosen("pass-minutes", 180, 10 + 2 * h)), ev("a", 3, 20, Kind.Set("delay-hours", 48)))
        assertEquals(120L, fold(es, 10 + 3 * h).settings.passMinutes)
        assertEquals(180L, fold(es, 10 + 48 * h).settings.passMinutes)
        assertEquals(10 + 48 * h, fold(es, 10 + 3 * h).requests[0].ready)
    }

    @Test
    fun a_clock_far_ahead_cant_hold_back_later_events() {
        val es = listOf(genesis(), ev("a", 2, 10 + 1000 * h, Kind.Set("passes-per-week", 3)), ev("a", 3, 20, Kind.Set("passes-per-week", 2)))
        assertEquals(2L, fold(es, 10 + 3 * h).settings.passesPerWeek)
    }

    @Test
    fun passes_never_add_up_past_the_weekly_ceiling() {
        val es = listOf(genesis(), ev("a", 2, 10, Kind.Loosen("passes-per-week", 14, 10 + 2 * h)))
        // 14 passes of 120 minutes is 28 hours: past the 12-hour ceiling, so it doesn't apply.
        assertEquals(4L, fold(es, 10 + 3 * h).settings.passesPerWeek)
    }

    private fun rule(at: Long, seq: Long, name: String, kind: String, value: Long): Event {
        val key = "rule:$name"
        return ev("a", seq, at, when (kind) {
            "set" -> Kind.Set(key, value)
            "force" -> Kind.Force(key, value)
            else -> Kind.Loosen(key, value, at + 2 * h)
        })
    }

    @Test
    fun a_new_rule_applies_at_once() {
        val es = listOf(genesis(), rule(10, 2, "app:Snapchat", "set", 168))
        assertEquals(168L, fold(es, 11).settings.rules["app:snapchat"])
    }

    @Test
    fun removing_a_rule_waits_the_time_lock_only() {
        val es = listOf(genesis(), rule(10, 2, "app:snapchat", "set", 168), rule(20, 3, "app:snapchat", "loosen", 0))
        // A week rule still goes on the 2-hour lock.
        val v = fold(es, 20 + h)
        assertEquals(168L, v.settings.rules["app:snapchat"])
        assertEquals(20 + 2 * h, v.requests[0].ready)
        assertEquals("remove the rule for the app Snapchat", v.requests[0].what)
        assertTrue(fold(es, 20 + 2 * h).settings.rules.isEmpty())
    }

    @Test
    fun a_never_rule_and_a_removal_asked_for_thirty_days_wait_the_time_lock() {
        val es = mutableListOf(genesis(), rule(10, 2, "site:example.com", "set", RULE_NEVER), rule(20, 3, "site:example.com", "loosen", 24))
        assertEquals(RULE_NEVER, fold(es, 20 + h).settings.rules["site:example.com"])
        assertEquals(24L, fold(es, 20 + 2 * h).settings.rules["site:example.com"])
        // Saved by an older build with the rule's own 30 days.
        es[2] = ev("a", 3, 20, Kind.Loosen("rule:site:example.com", 0, 20 + 30 * 24 * h))
        assertTrue(fold(es, 20 + 2 * h).settings.rules.isEmpty())
    }

    @Test
    fun a_longer_rule_replaces_a_waiting_removal() {
        val es = listOf(
            genesis(),
            rule(10, 2, "app:snapchat", "set", 24),
            rule(20, 3, "app:snapchat", "loosen", 0),
            rule(30, 4, "app:snapchat", "set", 168),
        )
        val v = fold(es, 400 * h)
        assertEquals(168L, v.settings.rules["app:snapchat"])
        assertTrue(v.requests.isEmpty())
    }

    @Test
    fun a_shorter_rule_sent_as_a_set_is_ignored_and_a_parent_can_force_it() {
        val es = mutableListOf(genesis(), rule(10, 2, "app:snapchat", "set", 168), rule(20, 3, "app:snapchat", "set", 1))
        assertEquals(168L, fold(es, 30).settings.rules["app:snapchat"])
        es += rule(40, 4, "app:snapchat", "force", 0)
        assertTrue(fold(es, 50).settings.rules.isEmpty())
    }

    @Test
    fun a_kept_rule_goes_with_the_rule_and_doesnt_come_back_with_a_new_one() {
        val es = mutableListOf(
            genesis(),
            rule(10, 2, "app:snapchat", "set", 24),
            ev("a", 3, 11, Kind.Set("keep:app:snapchat", 1)),
            // Keeping a rule that isn't there does nothing.
            ev("a", 4, 12, Kind.Set("keep:app:reddit", 1)),
        )
        assertEquals(listOf("app:snapchat"), fold(es, 13).settings.keep.toList())
        es += rule(20, 5, "app:snapchat", "force", 0)
        es += rule(30, 6, "app:snapchat", "set", 24)
        assertTrue(fold(es, 31).settings.keep.isEmpty())
    }

    @Test
    fun letting_passes_lift_a_kept_rule_waits_the_time_lock() {
        val es = listOf(
            genesis(),
            rule(10, 2, "app:snapchat", "set", 168),
            ev("a", 3, 11, Kind.Set("keep:app:snapchat", 1)),
            // Asked with only the 2-hour lock.
            ev("a", 4, 20, Kind.Loosen("keep:app:snapchat", 0, 20 + 2 * h)),
        )
        assertTrue("app:snapchat" in fold(es, 20 + h).settings.keep)
        assertTrue(fold(es, 20 + 2 * h).settings.keep.isEmpty())
        assertEquals(Target.Keep("site:example.com"), Target.parse("keep:site:Example.com"))
    }

    @Test
    fun rule_names_and_waits() {
        assertEquals("app:com.snapchat.android", Words.ruleName("app:Com.Snapchat.Android"))
        assertEquals("site:example.com", Words.ruleName("site:https://www.Example.com/"))
        assertNull(Words.ruleName("game:x"))
        assertNull(Words.ruleName("site:a b.com"))
        assertNull(Words.ruleName("app:x"))
        assertNull(Words.ruleName("site:com"))
        assertNull(Words.ruleName("site:www.com"))
        assertNull(Words.ruleName("site:a..b"))
        assertNull(Words.ruleName("site:example.com."))
        assertEquals("word:casino", Words.ruleName("word: Casino "))
        assertEquals("word:سكس", Words.ruleName("word:سكس"))
        assertNull(Words.ruleName("word:two words"))
        assertNull(Words.ruleName("word:x"))
        assertNull(Words.ruleName("word:a.b"))
        assertNull(Words.parseWait("99999999999999999d"))
        assertEquals(168L, Words.parseWait("7d"))
        assertEquals(36L, Words.parseWait("36h"))
        assertEquals(RULE_NEVER, Words.parseWait("never"))
        assertEquals(0L, Words.parseWait("off"))
        assertNull(Words.parseWait("31d"))
        assertNull(Words.parseWait("-3"))
        assertEquals("7 days", Words.waitText(168))
        assertEquals("1 day", Words.waitText(24))
        assertEquals("36 hours", Words.waitText(36))
        assertEquals(RULE_NEVER, Words.clampRule(RULE_NEVER + 5))
        assertEquals(RULE_MAX_HOURS, Words.clampRule(5000))
        // Only A to Z lowercase: the Kelvin sign doesn't turn into a k.
        assertNull(Words.ruleName("app:Keep"))
    }

    @Test
    fun older_settings_without_rules_still_read() {
        val s = Settings.fromJson(JSONObject("""{"passes_per_week":4,"pass_minutes":60,"delay_hours":24,"site_filter":true,"time_zone":"UTC"}"""))
        assertTrue(s.rules.isEmpty())
        assertEquals(24 * 60L, s.delayMinutes)
        assertEquals(Clock.SATURDAY_8, s.week())
    }

    @Test
    fun a_lock_in_minutes_also_goes_out_in_hours_for_older_devices() {
        val out = Settings(delayMinutes = 90).toJson()
        assertEquals(90L, out.getLong("delay_minutes"))
        assertEquals(2L, out.getLong("delay_hours"))
        assertEquals(90L, Settings.fromJson(out).delayMinutes)
        assertEquals(0L, Settings.fromJson(Settings(delayMinutes = 0).toJson()).delayMinutes)
    }

    @Test
    fun older_events_in_hours_fold_as_minutes() {
        var es = listOf(genesis(), ev("a", 2, 10, Kind.Set("delay-hours", 48)))
        assertEquals(48 * 60L, fold(es, 20).settings.delayMinutes)
        es = listOf(genesis(), ev("a", 2, 10, Kind.Loosen("delay-hours", 1, 10 + 2 * h)))
        assertEquals(60L, fold(es, 10 + 2 * h).settings.delayMinutes)
    }

    @Test
    fun overspend_is_paid_off_however_long_devices_were_apart() {
        val cairo = Clock.zone("Africa/Cairo")
        val now = utc("2026-11-16T10:00:00Z")
        val es = mutableListOf(genesis())
        // Three weeks ago: 12 passes against 4 allowed (8 over). The two weeks since pay back 4 each.
        val old = Clock.weekId(now - 21 * 86400, cairo)
        for (i in 0 until 12) es += ev("a", 10L + i, now - 21 * 86400 + i, Kind.Pass(old, 0))
        assertEquals(4L, fold(es, now).passesLeft(now))
        val older = Clock.weekId(now - 14 * 86400, cairo)
        es += ev("a", 40, now - 14 * 86400, Kind.Pass(older, 0))
        // 8 over, then a week with 1 used pays back 3: 5 over; the last week pays back 4: 1 still owed.
        assertEquals(3L, fold(es, now).passesLeft(now))
    }

    @Test
    fun passes_used_apart_count_and_overspend_carries() {
        val cairo = Clock.zone("Africa/Cairo")
        val now = utc("2026-11-16T10:00:00Z")
        val thisWeek = Clock.weekId(now, cairo)
        val prev = Clock.previousWeekId(now, cairo)
        val es = mutableListOf(genesis())
        for ((i, d) in listOf("a", "b", "a", "b", "a").withIndex()) es += ev(d, 10L + i, now - 8 * 86400 + i, Kind.Pass(prev, 0))
        es += ev("a", 30, now - 10, Kind.Pass(thisWeek, 0))
        // 5 used last week with 4 allowed: 1 owed, and 1 used this week
        assertEquals(2L, fold(es, now).passesLeft(now))
    }

    @Test
    fun short_ids_match_the_pc() {
        // The PC's FNV-1a names, so waiting requests keep their ids across the port.
        val id = Event.shortId("a1b2c3d4e5f6:2")
        assertEquals(4, id.length)
        assertTrue(id[0] in 'g'..'v')
        assertEquals("r12b", Event.shortId("a1b2c3d4e5f6:6"))
    }
}
