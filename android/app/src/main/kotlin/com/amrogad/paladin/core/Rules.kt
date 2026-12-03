package com.amrogad.paladin.core

import org.json.JSONArray
import org.json.JSONObject
import java.time.ZoneId
import java.util.PriorityQueue
import java.util.TreeMap
import java.util.TreeSet

/** The rules every Paladin device shares, kept as an append-only list of events. Folding the same events always
 *  gives the same result, on any device, in any order they arrived. */

/** Passes switch everything off at once, so they only come with a time lock at least this long. */
const val PASS_MIN_LOCK_HOURS = 12L
/** A rule whose app or site never unblocks. */
const val RULE_NEVER = 100_000L
/** The longest wait a rule can set, and the longest that removing or shortening a rule waits. */
const val RULE_MAX_HOURS = 30 * 24L
/** Passes in a week can add up to this many minutes at most, so one wait can't turn into "always off". */
const val WEEKLY_PASS_MINUTES = 12 * 60L
/** A ready request that needs a "go" lapses this long after it became ready. */
const val READY_LAPSE = 24 * 3600L

internal fun satMul(a: Long, b: Long): Long {
    val r = a * b
    if (a != 0L && (r / a != b || (a == -1L && b == Long.MIN_VALUE))) {
        return if ((a < 0) == (b < 0)) Long.MAX_VALUE else Long.MIN_VALUE
    }
    return r
}

internal fun satAdd(a: Long, b: Long): Long {
    val r = a + b
    if (((a xor r) and (b xor r)) < 0) return if (a < 0) Long.MIN_VALUE else Long.MAX_VALUE
    return r
}

/** Lowercases only A to Z, as the PC does, so no other letter turns into one of them. */
internal fun asciiLower(s: String): String =
    buildString(s.length) { for (c in s) append(if (c in 'A'..'Z') c + 32 else c) }

internal fun words(s: String): List<String> = s.split(Regex("[\\s\\p{Z}]+")).filter { it.isNotEmpty() }

/** A whole number as the PC reads one: an optional sign, then digits only. */
internal fun wholeNumber(s: String): Long? = if (Regex("[+-]?[0-9]+").matches(s)) s.toLongOrNull() else null

class Settings(
    var passesPerWeek: Long = 4,
    var passMinutes: Long = 120,
    /** The time lock, in minutes. 0 is instant: loosening applies at once. */
    var delayMinutes: Long = 2 * 60,
    var siteFilter: Boolean = true,
    var timeZone: String = "Africa/Cairo",
    /** The weekday (0 Sunday to 6 Saturday) and hour the week's passes come back. */
    var weekDay: Long = Clock.MONDAY_0.day.toLong(),
    var weekHour: Long = Clock.MONDAY_0.hour.toLong(),
    /** The person's own rules, like "app:snapchat" or "site:example.com", each with the hours an unblock waits. */
    val rules: TreeMap<String, Long> = TreeMap(),
    /** Rules that stay in force during passes. A pass lifts every other rule. */
    val keep: TreeSet<String> = TreeSet(),
    /** New apps stay hidden until allowed. Shared only by a child's phone, which its parents manage. */
    var blockInstalls: Boolean = true,
    /** Apps that can't be cleared, stopped or uninstalled, by package. A child's phone only. */
    val protect: TreeSet<String> = TreeSet(),
    /** Apps a parent allowed, by package. A child's phone only. */
    val allow: TreeSet<String> = TreeSet(),
) {
    fun copy() = Settings(
        passesPerWeek, passMinutes, delayMinutes, siteFilter, timeZone, weekDay, weekHour, TreeMap(rules), TreeSet(keep),
        blockInstalls, TreeSet(protect), TreeSet(allow),
    )

    fun week() = WeekStart(minOf(weekDay, 6).toInt(), minOf(weekHour, 23).toInt())

    /** Builds before 2026-11-28 read the lock in whole hours, so it also goes out as `delay_hours`, rounded up. */
    fun toJson(): JSONObject = JSONObject()
        .put("passes_per_week", passesPerWeek)
        .put("pass_minutes", passMinutes)
        .put("delay_minutes", delayMinutes)
        .put("site_filter", siteFilter)
        .put("time_zone", timeZone)
        .put("week_day", weekDay)
        .put("week_hour", weekHour)
        .put("rules", JSONObject().also { o -> rules.forEach { (k, v) -> o.put(k, v) } })
        .put("keep", JSONArray(keep.toList()))
        .put("delay_hours", maxOf((delayMinutes + 59) / 60, 1))
        // Left out at their defaults, so groups that never use them read exactly as before.
        .also { o ->
            if (!blockInstalls) o.put("block_installs", false)
            if (protect.isNotEmpty()) o.put("protect", JSONArray(protect.toList()))
            if (allow.isNotEmpty()) o.put("allow", JSONArray(allow.toList()))
        }

    private fun parts() = listOf(passesPerWeek, passMinutes, delayMinutes, siteFilter, timeZone, weekDay, weekHour, rules, keep, blockInstalls, protect, allow)

    override fun equals(other: Any?) = other is Settings && parts() == other.parts()

    override fun hashCode() = parts().hashCode()

    companion object {
        /** Missing fields take the defaults, except the week, which was Saturday 08:00 before it could be set.
         *  A lock kept only in hours, by an older build, is read in minutes. A field of the wrong kind fails. */
        fun fromJson(o: JSONObject): Settings {
            val d = Settings()
            val delay = when {
                o.has("delay_minutes") -> o.long("delay_minutes")
                o.opt("delay_hours") is Int || o.opt("delay_hours") is Long -> satMul(o.long("delay_hours"), 60)
                else -> d.delayMinutes
            }
            val rules = TreeMap<String, Long>()
            if (o.has("rules")) {
                val r = o.obj("rules")
                for (k in r.keys()) rules[k] = r.long(k)
            }
            fun texts(key: String): TreeSet<String> {
                val out = TreeSet<String>()
                if (o.has(key)) {
                    val a = o.array(key)
                    for (i in 0 until a.length()) out += a.opt(i) as? String ?: throw BadData("`$key` holds something that isn't text")
                }
                return out
            }
            return Settings(
                passesPerWeek = o.longOr("passes_per_week", d.passesPerWeek),
                passMinutes = o.longOr("pass_minutes", d.passMinutes),
                delayMinutes = delay,
                siteFilter = if (o.has("site_filter")) o.flag("site_filter") else d.siteFilter,
                timeZone = if (o.has("time_zone")) o.text("time_zone") else d.timeZone,
                weekDay = if (o.has("week_day")) o.unsigned("week_day", 0xFFFF_FFFFL) else Clock.SATURDAY_8.day.toLong(),
                weekHour = if (o.has("week_hour")) o.unsigned("week_hour", 0xFFFF_FFFFL) else Clock.SATURDAY_8.hour.toLong(),
                rules = rules,
                keep = texts("keep"),
                blockInstalls = if (o.has("block_installs")) o.flag("block_installs") else d.blockInstalls,
                protect = texts("protect"),
                allow = texts("allow"),
            )
        }
    }
}

object Words {
    /** Hours, kept to a wait a rule can have: 0 (no rule), 1 to 30 days, or never. */
    fun clampRule(v: Long): Long = when {
        v <= 0 -> 0
        v >= RULE_NEVER -> RULE_NEVER
        else -> minOf(v, RULE_MAX_HOURS)
    }

    private fun trimAll(s: String, prefix: String): String {
        var t = s
        while (t.startsWith(prefix)) t = t.removePrefix(prefix)
        return t
    }

    /** "app:Snapchat" becomes "app:snapchat". Null when the kind isn't app, site or word, or the name has odd signs.
     *  A word is one whole word, in any language, that the site filter blocks in addresses and searches. */
    fun ruleName(s: String): String? {
        val t = s.trim()
        val colon = t.indexOf(':')
        if (colon < 0) return null
        val kind = asciiLower(t.substring(0, colon).trim())
        var target = asciiLower(t.substring(colon + 1).trim())
        if (kind == "word") return if (target.length in 2..100 && target.all { it.isLetterOrDigit() }) "word:$target" else null
        target = trimAll(trimAll(trimAll(target, "https://"), "http://"), "www.").trimEnd('/')
        val plain = target.all { (it in 'a'..'z') || (it in 'A'..'Z') || (it in '0'..'9') || it in "._-" }
        val tidy = !target.startsWith('.') && !target.endsWith('.') && !target.contains("..")
        val siteOk = kind != "site" || target.contains('.')
        if (kind != "app" && kind != "site" || target.length < 2 || target.length > 100 || !plain || !tidy || !siteOk) return null
        return "$kind:$target"
    }

    private val PACKAGE = Regex("[A-Za-z][A-Za-z0-9_]*(\\.[A-Za-z][A-Za-z0-9_]*)+")

    /** An Android package name as given, or null. */
    fun pkg(s: String): String? = s.trim().takeIf { it.length <= 200 && PACKAGE.matches(it) }

    /** Reads a rule's wait: "never", "off", days ("7d") or hours ("36", "36h"). */
    fun parseWait(s: String): Long? {
        val t = asciiLower(s.trim())
        val v = when (t) {
            "never" -> RULE_NEVER
            "off", "none", "remove" -> 0
            else -> {
                val (num, per) = when {
                    t.endsWith('d') -> t.dropLast(1) to 24L
                    t.endsWith('h') -> t.dropLast(1) to 1L
                    else -> t to 1L
                }
                val n = wholeNumber(num.trim())?.takeIf { it >= 0 } ?: return null
                try {
                    Math.multiplyExact(n, per)
                } catch (e: ArithmeticException) {
                    return null
                }
            }
        }
        return v.takeIf { it == 0L || it == RULE_NEVER || it in 1..RULE_MAX_HOURS }
    }

    /** A time lock for people: "instant", "45 minutes", "2 hours", "3 days". */
    fun lockText(minutes: Long): String = when {
        minutes <= 0 -> "instant"
        minutes % (24 * 60) == 0L -> "${minutes / (24 * 60)} day${if (minutes == 24 * 60L) "" else "s"}"
        minutes % 60 == 0L -> "${minutes / 60} hour${if (minutes == 60L) "" else "s"}"
        minutes == 1L -> "1 minute"
        else -> "$minutes minutes"
    }

    /** "7 days", "36 hours", "never". */
    fun waitText(hours: Long): String = when {
        hours >= RULE_NEVER -> "never"
        hours % 24 == 0L -> "${hours / 24} day${if (hours == 24L) "" else "s"}"
        hours == 1L -> "1 hour"
        else -> "$hours hours"
    }

    val DAYS = listOf("Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday")

    /** "sat 8", "Saturday 08:00", "6 8" or plain hours of the week ("152"). */
    fun parseWeekStart(s: String): Long? {
        val w = words(asciiLower(s.trim()))
        val first = w.getOrNull(0) ?: return null
        val hourWord = w.getOrNull(1) ?: return wholeNumber(first)?.takeIf { it in 0 until 7 * 24 }
        val day = wholeNumber(first)
            ?: DAYS.indexOfFirst { first.length >= 3 && asciiLower(it).startsWith(first) }.takeIf { it >= 0 }?.toLong()
            ?: return null
        val hour = wholeNumber(hourWord.substringBefore(':')) ?: return null
        return if (day in 0..6 && hour in 0..23 && w.size == 2) day * 24 + hour else null
    }
}

enum class Key(val id: String, val label: String, val lo: Long, val hi: Long) {
    PassesPerWeek("passes-per-week", "Passes per week", 0, 14),
    PassMinutes("pass-minutes", "Pass length", 5, 24 * 60),
    DelayMinutes("delay-minutes", "Time lock", 0, 30 * 24 * 60),
    SiteFilter("site-filter", "Site filter", 0, 1),
    BlockInstalls("block-installs", "Block new apps", 0, 1),
    /** When the week's passes come back, as weekday * 24 + hour (0 is Sunday 00:00, 152 Saturday 08:00). */
    WeekStart("week-start", "Passes reset", 0, 7 * 24 - 1);

    fun get(s: Settings): Long = when (this) {
        PassesPerWeek -> s.passesPerWeek
        PassMinutes -> s.passMinutes
        DelayMinutes -> s.delayMinutes
        SiteFilter -> if (s.siteFilter) 1 else 0
        BlockInstalls -> if (s.blockInstalls) 1 else 0
        WeekStart -> s.weekDay * 24 + s.weekHour
    }

    /** Puts a value, kept inside the setting's range whoever sent it. */
    fun put(s: Settings, value: Long) {
        val v = value.coerceIn(lo, hi)
        when (this) {
            PassesPerWeek -> s.passesPerWeek = v
            PassMinutes -> s.passMinutes = v
            DelayMinutes -> s.delayMinutes = v
            SiteFilter -> s.siteFilter = v != 0L
            BlockInstalls -> s.blockInstalls = v != 0L
            WeekStart -> {
                s.weekDay = v / 24
                s.weekHour = v % 24
            }
        }
    }

    /** True when going from `from` to `to` makes Paladin weaker. */
    fun loosens(from: Long, to: Long): Boolean = when (this) {
        DelayMinutes, SiteFilter, BlockInstalls -> to < from
        PassesPerWeek, PassMinutes -> to > from
        // Moving the reset either way can bring passes back early, so any move waits.
        WeekStart -> to != from
    }

    fun show(v: Long): String = when (this) {
        SiteFilter, BlockInstalls -> if (v != 0L) "on" else "off"
        WeekStart -> "${Words.DAYS[(v / 24).coerceIn(0, 6).toInt()]} ${"%02d".format(v % 24)}:00"
        else -> v.toString()
    }

    /** A value with its unit: "2 hours", "7 days", "Saturday 08:00". */
    fun showLong(v: Long): String = when {
        this == PassMinutes && v % 60 == 0L -> "${v / 60} hour${if (v == 60L) "" else "s"}"
        this == PassMinutes -> "$v minutes"
        this == DelayMinutes -> Words.lockText(v)
        else -> show(v)
    }

    fun describe(v: Long): String = when (this) {
        PassesPerWeek -> "$v passes a week"
        PassMinutes -> "passes of $v minutes"
        DelayMinutes -> if (v <= 0) "an instant time lock" else "a time lock of ${Words.lockText(v)}"
        SiteFilter -> "site filter ${show(v)}"
        BlockInstalls -> if (v != 0L) "block new apps" else "stop blocking new apps"
        WeekStart -> "passes reset ${show(v)}"
    }

    companion object {
        val ALL = listOf(PassesPerWeek, PassMinutes, DelayMinutes, SiteFilter, BlockInstalls)

        private fun norm(name: String) = asciiLower(name.trim()).replace('_', '-')

        fun parse(name: String): Key? = when (norm(name)) {
            "passes", "passes-per-week" -> PassesPerWeek
            "pass-minutes", "pass-length" -> PassMinutes
            "delay-minutes", "delay-hours", "delay", "time-lock" -> DelayMinutes
            "site-filter", "dns-filter" -> SiteFilter
            "block-installs" -> BlockInstalls
            "week-start", "week-reset", "passes-reset" -> WeekStart
            else -> null
        }

        /** How many of the setting's own units one of `name`'s units is: "delay-hours" counts in hours, so 60. */
        fun unitOf(name: String): Long = when (norm(name)) {
            "delay-hours", "delay" -> 60
            else -> 1
        }
    }
}

/** A setting or one of the person's own rules: what a Set, Loosen or Force event changes. */
sealed class Target {
    data class Of(val key: Key) : Target()
    data class Rule(val rule: String) : Target()
    /** Whether a rule stays in force during passes: 1 yes, 0 no. */
    data class Keep(val rule: String) : Target()
    /** Whether an app on a child's phone is protected: 1 yes, 0 no. */
    data class Protect(val pkg: String) : Target()
    /** Whether a parent allowed an app on a child's phone: 1 yes, 0 no. */
    data class Allow(val pkg: String) : Target()

    fun name(): String = when (this) {
        is Of -> key.id
        is Rule -> "rule:$rule"
        is Keep -> "keep:$rule"
        is Protect -> "protect:$pkg"
        is Allow -> "allow:$pkg"
    }

    fun get(s: Settings): Long = when (this) {
        is Of -> key.get(s)
        is Rule -> s.rules[rule] ?: 0
        is Keep -> if (rule in s.keep) 1 else 0
        is Protect -> if (pkg in s.protect) 1 else 0
        is Allow -> if (pkg in s.allow) 1 else 0
    }

    fun put(s: Settings, v: Long) {
        when (this) {
            is Of -> key.put(s, v)
            is Rule -> when (val c = Words.clampRule(v)) {
                0L -> {
                    s.rules.remove(rule)
                    s.keep.remove(rule)
                }
                else -> s.rules[rule] = c
            }
            // Only a rule that's there can be kept, so a rule added again later starts without it.
            is Keep -> if (v != 0L && s.rules.containsKey(rule)) s.keep.add(rule) else s.keep.remove(rule)
            is Protect -> if (v != 0L) s.protect.add(pkg) else s.protect.remove(pkg)
            is Allow -> if (v != 0L) s.allow.add(pkg) else s.allow.remove(pkg)
        }
    }

    fun loosens(from: Long, to: Long): Boolean = when (this) {
        is Of -> key.loosens(from, to)
        // Allowing an app is the looser way.
        is Allow -> to > from
        else -> to < from
    }

    fun show(v: Long): String = when (this) {
        is Of -> key.show(v)
        is Rule -> if (v <= 0) "off" else Words.waitText(v)
        is Keep, is Protect, is Allow -> if (v != 0L) "on" else "off"
    }

    /** The name as people read it: "Snapchat" for an app, the site as typed. */
    fun targetName(): String = when (this) {
        is Of -> key.label
        is Protect -> pkg
        is Allow -> pkg
        is Rule, is Keep -> {
            val r = if (this is Rule) rule else (this as Keep).rule
            val colon = r.indexOf(':')
            val kind = if (colon < 0) "app" else r.substring(0, colon)
            val target = if (colon < 0) r else r.substring(colon + 1)
            if (kind == "app") target.replaceFirstChar { it.uppercase() } else target
        }
    }

    fun describe(v: Long): String {
        val r = when (this) {
            is Of -> return key.describe(v)
            is Protect -> return if (v != 0L) "protect $pkg" else "stop protecting $pkg"
            is Allow -> return if (v != 0L) "allow $pkg" else "block $pkg again"
            is Rule -> rule
            is Keep -> rule
        }
        val kind = r.substringBefore(':', "app")
        val target = targetName()
        return when {
            this is Keep && v == 0L -> "passes lift the rule for the $kind $target"
            this is Keep -> "the rule for the $kind $target stays during passes"
            v == 0L -> "remove the rule for the $kind $target"
            v >= RULE_NEVER -> "the $kind $target never unblocks"
            else -> "the $kind $target waits ${Words.waitText(v)} to unblock"
        }
    }

    companion object {
        fun parse(name: String): Target? {
            val n = name.trim()
            if (n.startsWith("rule:")) return Words.ruleName(n.removePrefix("rule:"))?.let { Rule(it) }
            if (n.startsWith("keep:")) return Words.ruleName(n.removePrefix("keep:"))?.let { Keep(it) }
            if (n.startsWith("protect:")) return Words.pkg(n.removePrefix("protect:"))?.let { Protect(it) }
            if (n.startsWith("allow:")) return Words.pkg(n.removePrefix("allow:"))?.let { Allow(it) }
            return Key.parse(n)?.let { Of(it) }
        }
    }
}

sealed class Kind {
    /** The first event of a group: its starting settings. */
    data class Genesis(val settings: Settings) : Kind()
    /** A stricter value; applies at once (a looser value here is ignored). */
    data class Set(val key: String, val value: Long) : Kind()
    /** A looser value; applies by itself at `ready` unless cancelled first. */
    data class Loosen(val key: String, val value: Long, val ready: Long) : Kind()
    /** A value applied at once whatever it is: a parent's PIN, or bringing in older settings. */
    data class Force(val key: String, val value: Long) : Kind()
    data class Cancel(val target: String) : Kind()
    data class Pass(val week: String, val until: Long) : Kind()
    /** Ends a pass or a pause early. */
    object Resume : Kind()
    data class PauseAsk(val ready: Long) : Kind()
    data class Pause(val request: String) : Kind()

    internal fun into(o: JSONObject) {
        when (this) {
            is Genesis -> o.put("type", "genesis").put("settings", settings.toJson())
            is Set -> o.put("type", "set").put("key", key).put("value", value)
            is Loosen -> o.put("type", "loosen").put("key", key).put("value", value).put("ready", ready)
            is Force -> o.put("type", "force").put("key", key).put("value", value)
            is Cancel -> o.put("type", "cancel").put("target", target)
            is Pass -> o.put("type", "pass").put("week", week).put("until", until)
            Resume -> o.put("type", "resume")
            is PauseAsk -> o.put("type", "pause_ask").put("ready", ready)
            is Pause -> o.put("type", "pause").put("request", request)
        }
    }

    companion object {
        internal fun from(o: JSONObject): Kind = when (val t = o.text("type")) {
            "genesis" -> Genesis(Settings.fromJson(o.obj("settings")))
            "set" -> Set(o.text("key"), o.long("value"))
            "loosen" -> Loosen(o.text("key"), o.long("value"), o.long("ready"))
            "force" -> Force(o.text("key"), o.long("value"))
            "cancel" -> Cancel(o.text("target"))
            "pass" -> Pass(o.text("week"), o.long("until"))
            "resume" -> Resume
            "pause_ask" -> PauseAsk(o.long("ready"))
            "pause" -> Pause(o.text("request"))
            else -> throw BadData("unknown event type `$t`")
        }
    }
}

data class Event(val device: String, val seq: Long, val at: Long, val kind: Kind) {
    val id: String get() = "$device:$seq"

    /** A short, stable name for showing a request to people, like "c3f1". */
    val short: String get() = shortId(id)

    fun toJson(): JSONObject = JSONObject().put("device", device).put("seq", seq).put("at", at).also { kind.into(it) }

    companion object {
        fun fromJson(o: JSONObject) = Event(o.text("device"), o.unsigned("seq"), o.long("at"), Kind.from(o))

        /** Always starts with a letter outside a-f, so it can't be mistaken for a PC's own numbered request. */
        fun shortId(id: String): String {
            var h = 2166136261L.toInt()
            for (b in id.toByteArray(Charsets.UTF_8)) h = (h xor (b.toInt() and 0xff)) * 16777619
            val letter = 'g' + ((h ushr 12) and 0xf)
            return letter + "%03x".format(h and 0xfff)
        }
    }
}

data class Request(val id: String, val short: String, val what: String, val ready: Long, val auto: Boolean)

data class View(
    val settings: Settings,
    val used: TreeMap<String, Long>,
    val passUntil: Long,
    val paused: Boolean,
    val requests: List<Request>,
) {
    fun tz(): ZoneId = Clock.zone(settings.timeZone)

    fun weekId(now: Long) = Clock.weekIdIn(now, tz(), settings.week())

    fun nextWeekStart(now: Long) = Clock.nextWeekStartIn(now, tz(), settings.week())

    fun protectionOff(now: Long) = paused || passUntil > now

    /** Passes used past the weekly number while devices were apart come off later weeks, however long the
     *  devices were apart, until they're paid off. */
    fun passesLeft(now: Long): Long {
        val per = settings.passesPerWeek
        val thisWeek = weekId(now)
        var debt = 0L
        var last: String? = null
        for ((week, used) in this.used.headMap(thisWeek, false)) {
            if (last != null) debt = maxOf(debt - per * maxOf(Clock.weeksBetween(last, week) - 1, 0), 0)
            debt = maxOf(debt + used - per, 0)
            last = week
        }
        if (last != null) debt = maxOf(debt - per * maxOf(Clock.weeksBetween(last, thisWeek) - 1, 0), 0)
        val used = this.used[thisWeek] ?: 0
        return maxOf(per - debt - used, 0)
    }
}

/** An event from a build that counted the time lock in hours, read in minutes. */
private fun hoursToMinutes(kind: Kind): Kind {
    fun fix(key: String, value: Long): Pair<String, Long>? {
        val unit = Key.unitOf(key)
        return if (unit != 1L && Key.parse(key) == Key.DelayMinutes) Key.DelayMinutes.id to satMul(value, unit) else null
    }
    return when (kind) {
        is Kind.Set -> fix(kind.key, kind.value)?.let { Kind.Set(it.first, it.second) } ?: kind
        is Kind.Loosen -> fix(kind.key, kind.value)?.let { Kind.Loosen(it.first, it.second, kind.ready) } ?: kind
        is Kind.Force -> fix(kind.key, kind.value)?.let { Kind.Force(it.first, it.second) } ?: kind
        else -> kind
    }
}

private val byDevice = compareBy<Event>({ it.device }, { it.seq })
private val byTime = compareBy<Event>({ it.at }, { it.device }, { it.seq })

/** What `fold` keeps while it walks through the events in time order. */
private class Folding(var settings: Settings, val forced: HashSet<String>) {
    val used = TreeMap<String, Long>()
    var passUntil = 0L
    var paused = false
    val superseded = HashSet<String>()
    val loosens = mutableListOf<Event>()
    val pauseAsks = mutableListOf<Event>()
    /** When each looser change or pause request really becomes ready (see `fold`). */
    val readyOf = HashMap<String, Long>()
    /** Looser changes waiting to apply, earliest first. */
    val pending = PriorityQueue<Pair<Long, Int>>(compareBy({ it.first }, { it.second }))

    /** Applies the looser changes that became ready up to `upto`. */
    fun mature(upto: Long, sorted: List<Event>, cancelledBefore: (String, Long) -> Boolean) {
        while (true) {
            val (ready, i) = pending.peek() ?: break
            if (ready > upto) break
            pending.poll()
            val e = sorted[i]
            val k = e.kind as? Kind.Loosen ?: continue
            // A raised lock moved this one later; the later entry applies it.
            if (readyOf[e.id] != ready) continue
            if (e.id in superseded || cancelledBefore(e.id, ready + 1)) continue
            val t = Target.parse(k.key) ?: continue
            val next = settings.copy()
            t.put(next, k.value)
            // Passes never add up to more than the weekly ceiling, whoever asked.
            val passKey = t == Target.Of(Key.PassesPerWeek) || t == Target.Of(Key.PassMinutes)
            if (next.passesPerWeek * next.passMinutes <= WEEKLY_PASS_MINUTES || !passKey) settings = next
        }
    }

    /** A looser change can't be ready sooner than the time lock in force when it was asked for, even when the
     *  device that asked hadn't yet heard about a longer lock. One ready the moment it was made is a parent's
     *  (PIN-checked) or brought in from older settings, and stands as it is. */
    fun readyAt(e: Event, askedReady: Long): Long {
        if (e.id in forced) return askedReady
        // Removing or shortening a rule waits as long as the rule does (up to 30 days).
        val ruleWait = when (val k = e.kind) {
            is Kind.Loosen -> when (val t = Target.parse(k.key)) {
                is Target.Rule -> minOf(Target.Rule(t.rule).get(settings), RULE_MAX_HOURS)
                // Letting passes lift a rule waits as long as removing it would.
                is Target.Keep -> minOf(Target.Rule(t.rule).get(settings), RULE_MAX_HOURS)
                else -> 0
            }
            else -> 0
        }
        return maxOf(askedReady, e.at + maxOf(maxOf(settings.delayMinutes, 0) * 60, ruleWait * HOUR))
    }
}

fun fold(events: List<Event>, now: Long): View {
    // A device's clock can't go backwards: an event never counts as earlier than one the same device made
    // before it, so setting a phone's clock back can't make a new request look old (and ready).
    val own = events.sortedWith(byDevice).toMutableList()
    val last = HashMap<String, Long>()
    val forced = HashSet<String>()
    for (i in own.indices) {
        var e = own[i]
        // A clock ahead can't push this device's later events into the future: no event counts as later than now.
        e = e.copy(at = minOf(e.at, now), kind = hoursToMinutes(e.kind))
        val ready = when (val k = e.kind) {
            is Kind.Loosen -> k.ready
            is Kind.PauseAsk -> k.ready
            else -> null
        }
        if (ready != null && ready <= e.at) forced += e.id
        val l = last[e.device] ?: Long.MIN_VALUE
        if (e.at < l) e = e.copy(at = l) else last[e.device] = e.at
        own[i] = e
    }
    val sorted = own.sortedWith(byTime)
    val cancels = HashMap<String, Long>()
    for (e in sorted) {
        val k = e.kind as? Kind.Cancel ?: continue
        cancels[k.target] = minOf(cancels[k.target] ?: e.at, e.at)
    }
    val cancelledBefore = { id: String, t: Long -> cancels[id]?.let { it < t } ?: false }

    val genesis = sorted.firstNotNullOfOrNull { (it.kind as? Kind.Genesis)?.settings }
    val f = Folding(genesis?.copy() ?: Settings(), forced)

    for ((i, e) in sorted.withIndex()) {
        if (e.at > now) break
        val t = e.at
        // Events at the same moment come before changes maturing then.
        f.mature(t - 1, sorted, cancelledBefore)
        when (val k = e.kind) {
            is Kind.Genesis, is Kind.Cancel -> {}
            is Kind.Set -> {
                val target = Target.parse(k.key) ?: continue
                val raised = target == Target.Of(Key.DelayMinutes) && k.value > f.settings.delayMinutes
                if (!target.loosens(target.get(f.settings), k.value)) target.put(f.settings, k.value)
                // A longer lock also slows what's already waiting: nothing gets out on the old, shorter one.
                if (raised) {
                    val lock = f.settings.delayMinutes * 60
                    val waiting = mutableListOf<Triple<String, Int, Long>>()
                    for (j in 0 until i) {
                        val x = sorted[j]
                        if (x.kind !is Kind.Loosen && x.kind !is Kind.PauseAsk || x.id in f.forced) continue
                        val r = f.readyOf[x.id] ?: continue
                        if (r >= t) waiting += Triple(x.id, j, maxOf(r, x.at + lock))
                    }
                    for ((id, j, r) in waiting) {
                        if (f.readyOf[id] != r) {
                            f.readyOf[id] = r
                            if (sorted[j].kind is Kind.Loosen) f.pending.add(r to j)
                        }
                    }
                }
                // A stricter value replaces any looser change still waiting for the same setting.
                for (l in f.loosens) {
                    val lk = l.kind as? Kind.Loosen ?: continue
                    if (Target.parse(lk.key) == target && (f.readyOf[l.id] ?: Long.MIN_VALUE) >= t) f.superseded += l.id
                }
            }
            is Kind.Force -> Target.parse(k.key)?.put(f.settings, k.value)
            is Kind.Loosen -> {
                val r = f.readyAt(e, k.ready)
                f.readyOf[e.id] = r
                f.pending.add(r to i)
                f.loosens += e
            }
            is Kind.Pass -> {
                f.used[k.week] = (f.used[k.week] ?: 0) + 1
                // A pass never runs longer than the pass length in force, whoever sent it.
                f.passUntil = maxOf(f.passUntil, minOf(k.until, satAdd(t, maxOf(f.settings.passMinutes, 0) * 60)))
            }
            Kind.Resume -> {
                if (f.passUntil > t) f.passUntil = t
                f.paused = false
            }
            is Kind.PauseAsk -> {
                f.readyOf[e.id] = f.readyAt(e, k.ready)
                f.pauseAsks += e
            }
            is Kind.Pause -> {
                val ready = f.readyOf[k.request]
                val ok = f.pauseAsks.any { it.id == k.request } &&
                    ready != null && ready <= t && t <= satAdd(ready, READY_LAPSE) &&
                    !cancelledBefore(k.request, t + 1)
                if (ok) {
                    f.paused = true
                    f.pauseAsks.removeAll { it.id == k.request }
                }
            }
        }
    }
    f.mature(now, sorted, cancelledBefore)

    val requests = mutableListOf<Request>()
    for (l in f.loosens) {
        val k = l.kind as? Kind.Loosen ?: continue
        val ready = f.readyOf.getValue(l.id)
        if (ready > now && l.id !in f.superseded && !cancelledBefore(l.id, now + 1)) {
            val what = Target.parse(k.key)?.describe(k.value) ?: k.key
            requests += Request(l.id, l.short, what, ready, true)
        }
    }
    for (a in f.pauseAsks) {
        val ready = f.readyOf.getValue(a.id)
        if (!cancelledBefore(a.id, now + 1) && now <= satAdd(ready, READY_LAPSE)) {
            requests += Request(a.id, a.short, "pause", ready, false)
        }
    }
    return View(f.settings, f.used, f.passUntil, f.paused, requests)
}
