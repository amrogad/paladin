package com.amrogad.paladin.core

import org.json.JSONObject
import java.io.File
import java.io.FileOutputStream
import java.nio.charset.CodingErrorAction
import java.nio.file.Files
import java.nio.file.StandardCopyOption
import java.security.SecureRandom
import java.util.TreeMap

class Meta(
    val device: String,
    val name: String,
    var seq: Long,
    /** The group this device syncs with; set by pairing. Base64 of the 32-byte key. */
    var groupKey: String? = null,
    var groupId: String? = null,
    /** Names of the other devices in the group, as they last introduced themselves. */
    val peerNames: TreeMap<String, String> = TreeMap(),
    /** Names given to the other devices on this one, like a child's name for their phone. They stay here. */
    val labels: TreeMap<String, String> = TreeMap(),
    /** What each other device said it's for: "self", "child" or "parent". */
    val peerRoles: TreeMap<String, String> = TreeMap(),
) {
    /** Labels and roles are left out while there are none, so the file reads as it always did. */
    fun toJson(): JSONObject = JSONObject()
        .put("device", device)
        .put("name", name)
        .put("seq", seq)
        .put("group_key", groupKey ?: JSONObject.NULL)
        .put("group_id", groupId ?: JSONObject.NULL)
        .put("peer_names", texts(peerNames))
        .also { o ->
            if (labels.isNotEmpty()) o.put("labels", texts(labels))
            if (peerRoles.isNotEmpty()) o.put("peer_roles", texts(peerRoles))
        }

    companion object {
        private fun texts(m: Map<String, String>) = JSONObject().also { o -> m.forEach { (k, v) -> o.put(k, v) } }

        private fun texts(o: JSONObject, key: String): TreeMap<String, String> {
            val out = TreeMap<String, String>()
            if (o.has(key)) {
                val p = o.obj(key)
                for (k in p.keys()) out[k] = p.text(k)
            }
            return out
        }

        fun fromJson(o: JSONObject): Meta = Meta(
            o.text("device"), o.text("name"), o.unsigned("seq"), o.textOrNull("group_key"), o.textOrNull("group_id"),
            texts(o, "peer_names"), texts(o, "labels"), texts(o, "peer_roles"),
        )
    }
}

private val random = SecureRandom()

fun randomHex(bytes: Int): String {
    val buf = ByteArray(bytes)
    random.nextBytes(buf)
    return buf.joinToString("") { "%02x".format(it.toInt() and 0xff) }
}

/** The tmp file next to `path`, named as the PC names it ("meta.json" writes through "meta.tmp"). */
private fun tmpFor(path: File): File {
    val n = path.name
    val dot = n.lastIndexOf('.')
    return File(path.parentFile, (if (dot > 0) n.substring(0, dot) else n) + ".tmp")
}

internal fun writeAtomic(path: File, data: ByteArray) {
    val tmp = tmpFor(path)
    FileOutputStream(tmp).use { f ->
        f.write(data)
        f.fd.sync()
    }
    Files.move(tmp.toPath(), path.toPath(), StandardCopyOption.REPLACE_EXISTING, StandardCopyOption.ATOMIC_MOVE)
}

/** A file's text with any bytes that aren't UTF-8 turned into a replacement sign, so one damaged line can't hide
 *  the lines around it. Null only when the file isn't there: a file that's there but can't be read throws, so it
 *  never looks like a new store. */
internal fun readText(f: File): String? {
    if (!f.exists()) return null
    return Charsets.UTF_8.newDecoder()
        .onMalformedInput(CodingErrorAction.REPLACE)
        .onUnmappableCharacter(CodingErrorAction.REPLACE)
        .decode(java.nio.ByteBuffer.wrap(f.readBytes()))
        .toString()
}

/** One device's copy of the shared rules: its events on disk, and the actions that add to them.
 *  Callers hold the store's own lock (`synchronized(store)`) around every use. */
class Store private constructor(private val dir: File, var meta: Meta, val events: MutableList<Event>) {

    /** Saves another device's name, and what it's for, when they change. Nothing about what anyone browses. */
    fun rememberPeer(device: String, name: String, role: String = "") {
        var changed = false
        if (name.isNotEmpty() && meta.peerNames[device] != name) {
            meta.peerNames[device] = name
            changed = true
        }
        if (role.isNotEmpty() && meta.peerRoles[device] != role) {
            meta.peerRoles[device] = role
            changed = true
        }
        if (changed) saveMeta()
    }

    /** Names another device on this one only, like "Omar's phone". Empty takes the name off. */
    fun label(device: String, text: String) {
        val t = text.trim().codePoints().limit(40).toArray().let { String(it, 0, it.size) }.trim()
        if (t.isEmpty()) meta.labels.remove(device) else meta.labels[device] = t
        saveMeta()
    }

    fun saveMeta() {
        val bytes = meta.toJson().toString(2).toByteArray()
        writeAtomic(File(dir, "meta.json"), bytes)
        writeAtomic(File(dir, "meta.json.bak"), bytes)
    }

    private fun saveEvents() {
        val out = StringBuilder()
        for (e in events) out.append(e.toJson().toString()).append('\n')
        writeAtomic(File(dir, "events.jsonl"), out.toString().toByteArray())
    }

    fun append(kind: Kind, now: Long): Event {
        // Never dated before the latest event this device already knows about (from any device), so a clock set
        // back can't make a new request look old and ready.
        val floor = events.maxOfOrNull { it.at } ?: Long.MIN_VALUE
        meta.seq += 1
        val e = Event(meta.device, meta.seq, maxOf(now, floor), kind)
        saveMeta()
        FileOutputStream(File(dir, "events.jsonl"), true).use { f ->
            f.write((e.toJson().toString() + "\n").toByteArray())
            f.fd.sync()
        }
        events += e
        return e
    }

    fun view(now: Long): View = fold(events, now)

    /** Highest event number seen from each device. */
    fun have(): TreeMap<String, Long> {
        val have = TreeMap<String, Long>()
        for (e in events) have[e.device] = maxOf(have[e.device] ?: 0, e.seq)
        return have
    }

    fun missingFor(theirs: Map<String, Long>): List<Event> =
        events.filter { e -> theirs[e.device]?.let { e.seq > it } ?: true }

    /** Adds events from another device. Returns how many were new. */
    fun merge(incoming: List<Event>): Int {
        val known = events.mapTo(HashSet()) { it.id }
        var added = 0
        for (e in incoming) {
            // Our own events from an older copy of this store: keep counting after them.
            if (e.device == meta.device && e.seq > meta.seq) meta.seq = e.seq
            if (known.add(e.id)) {
                events += e
                added++
            }
        }
        if (added > 0) {
            saveEvents()
            saveMeta()
        }
        return added
    }

    /** Joins a group. Both sides' histories are kept: this device's passes, waiting requests and stricter
     *  settings carry into the group, so joining never loosens anything. */
    fun join(groupId: String, keyB64: String, incoming: List<Event>, now: Long) {
        val before = view(now).settings
        val old = events.filter { it.kind !is Kind.Genesis }
        events.clear()
        events += incoming
        val known = events.mapTo(HashSet()) { it.id }
        events += old.filter { it.id !in known }
        events.filter { it.device == meta.device }.maxOfOrNull { it.seq }?.let { meta.seq = maxOf(meta.seq, it) }
        meta.groupId = groupId
        meta.groupKey = keyB64
        saveEvents()
        saveMeta()
        val after = view(now).settings
        for (k in Key.ALL) {
            if (k.loosens(k.get(before), k.get(after))) append(Kind.Set(k.id, k.get(before)), now)
        }
        // This device's own rules come along too: joining never drops a rule.
        for ((rule, hours) in before.rules) {
            if ((after.rules[rule] ?: 0) < hours) append(Kind.Set("rule:$rule", hours), now)
        }
    }

    /** Stops syncing; the rules stay as they are. */
    fun leave() {
        meta.groupKey = null
        meta.groupId = null
        saveMeta()
    }

    fun startPass(now: Long, parentOk: Boolean): String {
        val v = view(now)
        if (v.paused) return "Paladin is paused, so everything is already off."
        if (v.passUntil > now) return "A pass is already running, ${Clock.left(v.passUntil - now)} left."
        val tz = v.tz()
        if (!parentOk && v.settings.delayMinutes < PASS_MIN_LOCK_HOURS * 60) {
            return "Passes come with a time lock of $PASS_MIN_LOCK_HOURS hours or more. Raise the time lock first (that's instant), or ask to pause instead."
        }
        if (!parentOk && v.passesLeft(now) == 0L) {
            return "No passes left this week. They come back ${Clock.localText(v.nextWeekStart(now), tz)}."
        }
        val until = now + v.settings.passMinutes * 60
        append(Kind.Pass(v.weekId(now), until), now)
        return "Pass started: everything is off for ${v.settings.passMinutes} minutes, until ${Clock.localText(until, tz)}. " +
            "${maxOf(v.passesLeft(now) - 1, 0)} left this week."
    }

    fun resume(now: Long): String {
        if (!view(now).protectionOff(now)) return "Nothing to resume: Paladin is on."
        append(Kind.Resume, now)
        return "Everything is back on."
    }

    /** Stricter values apply now. Looser ones wait the time lock, or apply now when a parent approved. */
    fun change(name: String, value: String, now: Long, parentOk: Boolean): String = when (val t = Target.parse(name)) {
        is Target.Of -> changeKey(t.key, value, Key.unitOf(name), now, parentOk)
        is Target.Rule -> changeRule(t.rule, value, now, parentOk)
        is Target.Keep -> changeKeep(t.rule, value, now, parentOk)
        is Target.Protect, is Target.Allow -> changeApp(t, value, now, parentOk)
        null -> if (name.trim().startsWith("rule:") || name.trim().startsWith("keep:")) {
            "A rule is for an app or a site, named with plain letters, digits, dots or dashes."
        } else {
            "Unknown setting '$name'."
        }
    }

    /** The person's own rule for an app or site. A new or longer wait applies now; a shorter one or removing it
     *  waits as long as the rule itself (up to 30 days) or the time lock, whichever is longer. */
    private fun changeRule(rule: String, value: String, now: Long, parentOk: Boolean): String {
        val wait = Words.parseWait(value) ?: return "'$value' isn't a wait. Use hours (36), days (7d, up to 30d), never, or off."
        val t = Target.Rule(rule)
        val v = view(now)
        val current = t.get(v.settings)
        if (wait == current) return if (wait == 0L) "There's no rule for that." else "That rule is already ${t.show(wait)}."
        val who = t.targetName()
        fun said(x: Long) = when {
            x == 0L -> "Your $who rule is removed."
            x >= RULE_NEVER -> "$who now never unblocks."
            else -> "$who now waits ${Words.waitText(x)} to unblock."
        }
        if (!t.loosens(current, wait)) {
            append(Kind.Set(t.name(), wait), now)
            return said(wait)
        }
        if (parentOk) {
            append(Kind.Force(t.name(), wait), now)
            return said(wait)
        }
        v.requests.firstOrNull { it.what == t.describe(wait) }?.let { return "Already waiting, applies in ${Clock.left(it.ready - now)}." }
        val ready = now + maxOf(v.settings.delayMinutes * 60, minOf(current, RULE_MAX_HOURS) * 3600)
        append(Kind.Loosen(t.name(), wait, ready), now)
        val what = if (wait == 0L) "Removing your $who rule" else "Shortening your $who rule to ${t.show(wait)}"
        return "$what waits ${Clock.left(ready - now)}. Cancel it in Pending."
    }

    /** Whether a rule stays in force during passes. Keeping it applies now; letting passes lift it again waits as
     *  long as removing the rule would. */
    private fun changeKeep(rule: String, value: String, now: Long, parentOk: Boolean): String {
        val want = when (asciiLower(value.trim())) {
            "on", "yes", "true", "1" -> 1L
            "off", "no", "false", "0" -> 0L
            else -> return "'$value' isn't on or off."
        }
        val t = Target.Keep(rule)
        val v = view(now)
        val who = t.targetName()
        val hours = v.settings.rules[rule] ?: return "There's no rule for $who."
        val current = t.get(v.settings)
        if (want == current) {
            return if (want == 1L) "$who is already blocked in passes too." else "Passes already lift your $who rule."
        }
        fun said(x: Long) = if (x == 1L) "$who is now blocked in passes too." else "Passes lift your $who rule again."
        if (!t.loosens(current, want)) {
            append(Kind.Set(t.name(), want), now)
            return said(want)
        }
        if (parentOk) {
            append(Kind.Force(t.name(), want), now)
            return said(want)
        }
        v.requests.firstOrNull { it.what == t.describe(want) }?.let { return "Already waiting, applies in ${Clock.left(it.ready - now)}." }
        val ready = now + maxOf(v.settings.delayMinutes * 60, minOf(hours, RULE_MAX_HOURS) * 3600)
        append(Kind.Loosen(t.name(), want, ready), now)
        return "Letting passes lift your $who rule waits ${Clock.left(ready - now)}. Cancel it in Pending."
    }

    /** An app on a child's phone: protected, or allowed by a parent. The stricter way applies now; the looser one
     *  waits the time lock, or applies now with a parent's say-so. */
    private fun changeApp(t: Target, value: String, now: Long, parentOk: Boolean): String {
        val want = onOff(value) ?: return "'$value' isn't on or off."
        val v = view(now)
        val current = t.get(v.settings)
        val app = t.targetName()
        val said = when {
            t is Target.Protect && want == 1L -> "$app is protected."
            t is Target.Protect -> "$app is no longer protected."
            want == 1L -> "$app is allowed."
            else -> "$app is no longer allowed."
        }
        if (want == current) return said
        if (!t.loosens(current, want)) {
            append(Kind.Set(t.name(), want), now)
            return said
        }
        if (parentOk) {
            append(Kind.Force(t.name(), want), now)
            return said
        }
        v.requests.firstOrNull { it.what == t.describe(want) }?.let { return "Already waiting, applies in ${Clock.left(it.ready - now)}." }
        val ready = now + v.settings.delayMinutes * 60
        append(Kind.Loosen(t.name(), want, ready), now)
        return "That waits ${Clock.left(ready - now)}. Cancel it in Pending."
    }

    private fun onOff(value: String): Long? = when (asciiLower(value.trim())) {
        "on", "yes", "true", "1" -> 1L
        "off", "no", "false", "0" -> 0L
        else -> null
    }

    /** True when this change would loosen things, or can't be read (so a child's phone asks for the PIN either way). */
    fun ruleLoosens(name: String, value: String, now: Long): Boolean {
        val t = Target.parse(name)
        val wait = Words.parseWait(value)
        val s = view(now).settings
        return when (t) {
            is Target.Rule -> wait == null || t.loosens(t.get(s), wait)
            is Target.Keep, is Target.Protect, is Target.Allow -> onOff(value)?.let { t.loosens(t.get(s), it) } ?: true
            is Target.Of -> {
                val v = when (val w = asciiLower(value.trim())) {
                    "on", "yes", "true" -> 1L
                    "off", "no", "false" -> 0L
                    else -> wholeNumber(w)?.let { satMul(it, Key.unitOf(name)) }
                }
                v == null || t.key.loosens(t.get(s), v)
            }
            null -> true
        }
    }

    private fun changeKey(key: Key, raw: String, unit: Long, now: Long, parentOk: Boolean): String {
        val value = when {
            key == Key.WeekStart -> Words.parseWeekStart(raw)
                ?: return "'$raw' isn't a time in the week. Use a day and an hour, like 'sat 8'."
            else -> when (val w = asciiLower(raw.trim())) {
                "on", "yes", "true" -> 1L
                "off", "no", "false" -> 0L
                else -> satMul(wholeNumber(w) ?: return "'$raw' is not a number.", unit)
            }
        }
        if (value < key.lo || value > key.hi) {
            return "${key.label} must be between ${key.showLong(key.lo)} and ${key.showLong(key.hi)}."
        }
        val v = view(now)
        val current = key.get(v.settings)
        if (value == current) return "${key.label} is already ${key.showLong(value)}."
        if (key == Key.PassesPerWeek || key == Key.PassMinutes) {
            val next = v.settings.copy()
            // A waiting change to the other pass setting counts too, so two changes that are each fine alone can't
            // be refused silently when the second one comes due.
            for (other in listOf(Key.PassesPerWeek, Key.PassMinutes)) {
                if (other != key) pendingValue(v, other)?.let { other.put(next, maxOf(it, other.get(v.settings))) }
            }
            key.put(next, value)
            if (next.passesPerWeek * next.passMinutes > WEEKLY_PASS_MINUTES) {
                return "Passes can add up to ${WEEKLY_PASS_MINUTES / 60} hours a week at most " +
                    "(${next.passesPerWeek} passes of ${next.passMinutes} minutes would be more)."
            }
        }
        if (!key.loosens(current, value)) {
            append(Kind.Set(key.id, value), now)
            return "${key.label} is now ${key.showLong(value)}."
        }
        if (parentOk) {
            append(Kind.Force(key.id, value), now)
            return "${key.label} is now ${key.showLong(value)}."
        }
        v.requests.firstOrNull { it.what == key.describe(value) }?.let { return "Already waiting, applies in ${Clock.left(it.ready - now)}." }
        val ready = now + v.settings.delayMinutes * 60
        append(Kind.Loosen(key.id, value, ready), now)
        return "${key.label} goes from ${key.showLong(current)} to ${key.showLong(value)} in ${Clock.left(ready - now)}, by itself. Cancel it in Pending."
    }

    fun askPause(now: Long, parentOk: Boolean): String {
        val v = view(now)
        if (v.paused) return "Already paused."
        if (parentOk) {
            val ask = append(Kind.PauseAsk(now), now)
            append(Kind.Pause(ask.id), now)
            return "Paused: everything is off until resumed."
        }
        v.requests.firstOrNull { it.what == "pause" }?.let { return "Already waiting, ready in ${Clock.left(it.ready - now)}." }
        val ready = now + v.settings.delayMinutes * 60
        append(Kind.PauseAsk(ready), now)
        return "Pause is waiting, ready in ${Clock.left(ready - now)}. Then start it from Pending."
    }

    private fun find(short: String, now: Long): Request? = view(now).requests.firstOrNull { it.short == short || it.id == short }

    /** Runs a shared request whose wait is over. Null when no shared request has that id. */
    fun go(short: String, now: Long): String? {
        val r = find(short, now) ?: return null
        if (r.ready > now) return "Not yet. Ready in ${Clock.left(r.ready - now)}."
        if (r.auto) return "That one applies by itself."
        append(Kind.Pause(r.id), now)
        return "Paused: everything is off until resumed."
    }

    fun cancel(short: String, now: Long): String? {
        val r = find(short, now) ?: return null
        append(Kind.Cancel(r.id), now)
        return "Cancelled: ${r.what}."
    }

    companion object {
        /** A copy of another phone's group, kept here to manage it (a child's phone): its events as they came, with
         *  nothing of this phone's carried in, so its rules stay its own. The phone goes by the same id there. */
        fun replica(dir: File, device: String, name: String, groupId: String, key: String, events: List<Event>): Store {
            dir.mkdirs()
            if (!dir.isDirectory) throw java.io.IOException("can't make the folder ${dir.path}")
            val seq = events.filter { it.device == device }.maxOfOrNull { it.seq } ?: 0
            val store = Store(dir, Meta(device, name, seq, key, groupId), events.toMutableList())
            store.saveEvents()
            store.saveMeta()
            return store
        }

        /** Opens the store in `dir`, or starts a new one-device group with `defaults`, its first event dated `now`. */
        fun open(dir: File, name: String, defaults: Settings, now: Long): Store {
            dir.mkdirs()
            if (!dir.isDirectory) throw java.io.IOException("can't make the folder ${dir.path}")
            val metaFile = File(dir, "meta.json")
            fun read(f: File): Meta? = readText(f)?.let { t ->
                try {
                    Meta.fromJson(parseObject(t))
                } catch (e: BadData) {
                    null
                } catch (e: org.json.JSONException) {
                    null
                }
            }
            // A damaged meta.json falls back on its copy, so the device keeps its id and its pairing.
            val meta = read(metaFile) ?: read(File(dir, "meta.json.bak")) ?: run {
                if (metaFile.exists()) metaFile.renameTo(File(dir, "meta.json.bad"))
                val m = Meta(randomHex(6), name, 0)
                writeAtomic(metaFile, m.toJson().toString(2).toByteArray())
                m
            }
            val events = mutableListOf<Event>()
            var cut = false
            var unreadable = false
            val bad = StringBuilder()
            readText(File(dir, "events.jsonl"))?.let { text ->
                // A half-written last line from a power cut is dropped and the file rewritten, so the next event
                // isn't glued onto it.
                cut = text.isNotEmpty() && !text.endsWith('\n')
                val lines = text.split('\n')
                for ((i, raw) in lines.withIndex()) {
                    val line = raw.removeSuffix("\r")
                    if (line.isBlank()) continue
                    try {
                        events += Event.fromJson(parseObject(line))
                    } catch (e: Exception) {
                        cut = true
                        if (i < lines.size - 1) unreadable = true
                        bad.append(line).append("\n")
                    }
                }
            }
            // Whole lines and not one event that reads: starting over would drop every rule, so it doesn't open.
            // Only a half-written first event (a power cut on the very first save) starts a new store.
            if (events.isEmpty() && unreadable) throw BadData("the shared rules file can't be read, so nothing was changed")
            val store = Store(dir, meta, events)
            // After a crash between saving an event and the counter, the counter catches up, so no two events share an id.
            val ownMax = events.filter { it.device == meta.device }.maxOfOrNull { it.seq } ?: 0
            if (ownMax > meta.seq) {
                meta.seq = ownMax
                store.saveMeta()
            }
            if (cut) {
                // Lines that don't read are kept aside before the file is rewritten without them.
                if (bad.isNotEmpty()) java.io.FileOutputStream(File(dir, "events.bad"), true).use { it.write(bad.toString().toByteArray()) }
                store.saveEvents()
            }
            if (events.isEmpty()) store.append(Kind.Genesis(defaults), now)
            return store
        }
    }
}

/** The value a waiting automatic change to `key` will set, if one is waiting. */
private fun pendingValue(v: View, key: Key): Long? = v.requests.filter { it.auto }.firstNotNullOfOrNull { r ->
    val n = Regex("[0-9]+").find(r.what)?.value?.toLongOrNull() ?: return@firstNotNullOfOrNull null
    n.takeIf { key.describe(n) == r.what }
}
