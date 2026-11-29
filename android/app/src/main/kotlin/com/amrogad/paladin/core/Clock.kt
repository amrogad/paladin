package com.amrogad.paladin.core

import java.time.DayOfWeek
import java.time.Instant
import java.time.LocalDate
import java.time.ZoneId
import java.time.ZonedDateTime
import java.time.format.DateTimeFormatter
import java.util.Locale
import java.util.concurrent.atomic.AtomicLong

const val HOUR = 3600L
const val DAY = 24 * HOUR

/** When a week starts: a weekday (0 Sunday to 6 Saturday) and an hour, in the group's time zone. */
data class WeekStart(val day: Int, val hour: Int)

object Clock {
    /** Saturday 08:00: the week of every group made before weeks could start elsewhere. */
    val SATURDAY_8 = WeekStart(6, 8)
    /** New groups: Monday 00:00 in their own time zone. */
    val MONDAY_0 = WeekStart(1, 0)

    private val CAIRO: ZoneId = ZoneId.of("Africa/Cairo")
    private val zones: Set<String> by lazy { ZoneId.getAvailableZoneIds() }
    private val shown = DateTimeFormatter.ofPattern("EEE dd MMM HH:mm", Locale.ENGLISH)
    private val weekDate = DateTimeFormatter.ofPattern("uuuu-M-d", Locale.ROOT)

    /** The latest time handed out. Time never runs backwards, so setting the phone's clock back can't make a
     *  new request look old (and so already ready); it only makes waits longer. */
    private val last = AtomicLong(0)

    /** Time never shows earlier than this again: the latest moment the stored history reached. */
    fun raiseFloor(t: Long) {
        last.accumulateAndGet(t, ::maxOf)
    }

    fun now(): Long {
        val system = Math.floorDiv(System.currentTimeMillis(), 1000L)
        return maxOf(last.getAndAccumulate(system, ::maxOf), system)
    }

    /** Only region names count, as on the PC; anything else is Cairo. */
    fun zone(name: String): ZoneId = if (name in zones) ZoneId.of(name) else CAIRO

    fun local(ts: Long, tz: ZoneId): ZonedDateTime = Instant.ofEpochSecond(ts).atZone(tz)

    fun localText(ts: Long, tz: ZoneId): String = local(ts, tz).format(shown)

    fun left(seconds: Long): String {
        if (seconds <= 0) return "now"
        val minutes = (seconds + 59) / 60
        val d = minutes / (24 * 60)
        val h = minutes / 60 % 24
        val m = minutes % 60
        fun unit(n: Long, one: String, many: String) = "$n ${if (n == 1L) one else many}"
        return when {
            d == 0L && h == 0L -> unit(m, "minute", "minutes")
            d == 0L && m == 0L -> unit(h, "hour", "hours")
            d == 0L -> "${unit(h, "hour", "hours")} ${unit(m, "min", "min")}"
            h == 0L -> unit(d, "day", "days")
            else -> "${unit(d, "day", "days")} ${unit(h, "hour", "hours")}"
        }
    }

    private fun fromSunday(d: DayOfWeek) = d.value % 7

    fun weekStartIn(ts: Long, tz: ZoneId, w: WeekStart): LocalDate {
        val date = local(ts, tz).minusHours(minOf(w.hour, 23).toLong()).toLocalDate()
        val back = (fromSunday(date.dayOfWeek) + 7 - minOf(w.day, 6)) % 7
        return date.minusDays(back.toLong())
    }

    fun weekIdIn(ts: Long, tz: ZoneId, w: WeekStart): String = "w${weekStartIn(ts, tz, w)}"

    fun nextWeekStartIn(ts: Long, tz: ZoneId, w: WeekStart): Long {
        val at = weekStartIn(ts, tz, w).plusDays(7).atTime(minOf(w.hour, 23), 0)
        // A start that falls in a clock change's gap doesn't exist there; the week then runs a plain 7 days on.
        if (tz.rules.getValidOffsets(at).isEmpty()) return ts + 7 * DAY
        return at.atZone(tz).toEpochSecond()
    }

    fun weekId(ts: Long, tz: ZoneId) = weekIdIn(ts, tz, SATURDAY_8)

    fun previousWeekId(ts: Long, tz: ZoneId) = "w${weekStartIn(ts, tz, SATURDAY_8).minusDays(7)}"

    fun nextWeekStart(ts: Long, tz: ZoneId) = nextWeekStartIn(ts, tz, SATURDAY_8)

    /** Whole weeks from one week id to another ("w2026-11-14" to "w2026-11-28" is 2). */
    fun weeksBetween(from: String, to: String): Long {
        fun parse(w: String): LocalDate? = try {
            LocalDate.parse(w.trimStart('w'), weekDate)
        } catch (e: Exception) {
            null
        }
        val a = parse(from) ?: return 1
        val b = parse(to) ?: return 1
        return Math.floorDiv(b.toEpochDay() - a.toEpochDay(), 7L)
    }
}
