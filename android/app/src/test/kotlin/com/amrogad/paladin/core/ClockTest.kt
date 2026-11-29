package com.amrogad.paladin.core

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import java.time.OffsetDateTime

class ClockTest {
    private fun utc(s: String) = OffsetDateTime.parse(s).toEpochSecond()

    @Test
    fun time_never_runs_back_past_what_history_reached() {
        val ahead = System.currentTimeMillis() / 1000 + 60
        Clock.raiseFloor(ahead)
        assertTrue(Clock.now() >= ahead)
    }

    @Test
    fun week_resets_saturday_8am() {
        val cairo = Clock.zone("Africa/Cairo")
        assertEquals("w2026-11-14", Clock.weekId(utc("2026-11-15T05:59:00Z"), cairo))
        assertEquals("w2026-11-14", Clock.weekId(utc("2026-11-14T06:00:00Z"), cairo))
        assertEquals("w2026-11-07", Clock.weekId(utc("2026-11-14T05:59:00Z"), cairo))
        assertEquals("w2026-11-07", Clock.previousWeekId(utc("2026-11-16T10:00:00Z"), cairo))
        assertEquals(utc("2026-11-21T06:00:00Z"), Clock.nextWeekStart(utc("2026-11-16T10:00:00Z"), cairo))
    }

    @Test
    fun monday_weeks() {
        val cairo = Clock.zone("Africa/Cairo")
        // Mon 16 Nov 2026 00:00 Cairo is Sun 22:00 UTC
        assertEquals("w2026-11-09", Clock.weekIdIn(utc("2026-11-15T21:59:00Z"), cairo, Clock.MONDAY_0))
        assertEquals("w2026-11-16", Clock.weekIdIn(utc("2026-11-15T22:00:00Z"), cairo, Clock.MONDAY_0))
        assertEquals(utc("2026-11-22T22:00:00Z"), Clock.nextWeekStartIn(utc("2026-11-16T10:00:00Z"), cairo, Clock.MONDAY_0))
        assertEquals(2L, Clock.weeksBetween("w2026-11-14", "w2026-11-28"))
        assertEquals(1L, Clock.weeksBetween("w", "w2026-11-28"))
    }

    @Test
    fun other_zones_work() {
        val ny = Clock.zone("America/New_York")
        // Sat 14 Nov 2026 08:00 in New York is 13:00 UTC
        assertEquals("w2026-11-07", Clock.weekId(utc("2026-11-14T12:59:00Z"), ny))
        assertEquals("w2026-11-14", Clock.weekId(utc("2026-11-14T13:00:00Z"), ny))
        // Names the PC couldn't read are Cairo there too.
        assertEquals(Clock.zone("Africa/Cairo"), Clock.zone("+02:00"))
        assertEquals(Clock.zone("Africa/Cairo"), Clock.zone("Mars/Olympus"))
    }

    @Test
    fun times_read_for_people() {
        assertEquals("now", Clock.left(0))
        assertEquals("1 minute", Clock.left(1))
        assertEquals("2 hours", Clock.left(7200))
        assertEquals("1 hour 1 min", Clock.left(3660))
        assertEquals("1 day 23 hours", Clock.left(47 * HOUR))
        assertEquals("Mon 16 Nov 12:00", Clock.localText(utc("2026-11-16T10:00:00Z"), Clock.zone("Africa/Cairo")))
    }
}
