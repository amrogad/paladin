package com.amrogad.paladin

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject
import java.security.MessageDigest
import java.security.SecureRandom
import java.time.DayOfWeek
import java.time.Instant
import java.time.ZoneId
import java.time.temporal.TemporalAdjusters

/**
 * What the owner chose, and the time lock around it.
 * Making Paladin stricter applies at once. Loosening waits the lock delay (for myself),
 * or needs the parent PIN (for a child's phone).
 */
data class Rules(
    val mode: String = "self",
    val blockInstalls: Boolean = true,
    val dnsFilter: Boolean = true,
    val passesPerWeek: Int = 4,
    val passMinutes: Int = 60,
    val delayHours: Int = 24,
    val protectedApps: List<String> = listOf("com.brave.browser", "org.cygnusx1.continuum"),
    val setupDone: Boolean = false,
) {
    fun json(): JSONObject = JSONObject()
        .put("mode", mode).put("blockInstalls", blockInstalls).put("dnsFilter", dnsFilter)
        .put("passesPerWeek", passesPerWeek).put("passMinutes", passMinutes).put("delayHours", delayHours)
        .put("protectedApps", JSONArray(protectedApps)).put("setupDone", setupDone)

    companion object {
        private const val HOUR = 60 * 60 * 1000L
        private val WEEK_APPS = listOf(
            "reddit", "snapchat", "com.laurencedawson", "free.reddit.news", "ml.docilealligator", "org.quantumbadger",
            "me.ccrama", "com.onelouder.baconreader", "com.andrewshu.android", "com.rubenmayayo",
        )

        fun load(c: Context): Rules {
            val p = Guard.prefs(c)
            val text = p.getString("rules", null)
            if (text == null) {
                // A phone set up before the settings existed keeps its rules and skips the tour.
                return Rules(setupDone = p.getBoolean("baseline", false))
            }
            val o = JSONObject(text)
            val apps = o.optJSONArray("protectedApps") ?: JSONArray()
            return Rules(
                mode = o.optString("mode", "self"),
                blockInstalls = o.optBoolean("blockInstalls", true),
                dnsFilter = o.optBoolean("dnsFilter", true),
                passesPerWeek = o.optInt("passesPerWeek", 4),
                passMinutes = o.optInt("passMinutes", 60),
                delayHours = o.optInt("delayHours", 24),
                protectedApps = (0 until apps.length()).map { apps.getString(it) },
                setupDone = o.optBoolean("setupDone", false),
            )
        }

        fun save(c: Context, r: Rules) = Guard.prefs(c).edit().putString("rules", r.json().toString()).commit()

        fun now() = System.currentTimeMillis()

        fun protectionOn(c: Context): Boolean {
            val p = Guard.prefs(c)
            return !p.getBoolean("paused", false) && p.getLong("pass_until", 0) <= now()
        }

        // ---- the first-run tour ----

        fun finishSetup(c: Context, chosen: Rules, pin: String?): String {
            if (load(c).setupDone) return "Paladin is already set up."
            if (chosen.mode == "child") {
                if (pin == null || pin.length < 4) return "Choose a PIN of at least 4 digits."
                setPin(c, pin)
            }
            save(c, chosen.copy(setupDone = true))
            Guard.apply(c)
            return "Paladin is on."
        }

        private fun hash(pin: String, salt: String): String =
            MessageDigest.getInstance("SHA-256").digest("$salt:$pin".toByteArray()).joinToString("") { "%02x".format(it) }

        private fun setPin(c: Context, pin: String) {
            val salt = ByteArray(16).also { SecureRandom().nextBytes(it) }.joinToString("") { "%02x".format(it) }
            Guard.prefs(c).edit().putString("pin_salt", salt).putString("pin_hash", hash(pin, salt)).commit()
        }

        fun pinOk(c: Context, pin: String?): Boolean {
            val p = Guard.prefs(c)
            val salt = p.getString("pin_salt", null) ?: return false
            return pin != null && hash(pin, salt) == p.getString("pin_hash", null)
        }

        // ---- loosening goes through here ----

        /**
         * For a child's phone a correct PIN lets it through now. For myself it becomes a request that waits.
         * Returns null when it may happen now, or the message to show.
         */
        private fun gate(c: Context, kind: String, arg: String, pin: String?, wait: Long? = null): String? {
            val r = load(c)
            if (r.mode == "child") {
                return if (pinOk(c, pin)) null else "That needs the parent PIN."
            }
            val (req, fresh) = request(c, kind, arg, wait ?: (r.delayHours * HOUR))
            val whenText = waitText(req.getLong("ready") - now())
            return if (fresh) "Waiting: this happens $whenText. You can cancel it until then." else "Already waiting, $whenText. Asking again doesn't reset the clock."
        }

        fun waitText(ms: Long): String {
            if (ms <= 0) return "now"
            val minutes = (ms + 59_999) / 60_000
            val d = minutes / (24 * 60)
            val h = minutes / 60 % 24
            val m = minutes % 60
            return when {
                d > 0 -> "in ${d}d ${h}h"
                h > 0 -> "in ${h}h ${m}m"
                else -> "in ${m}m"
            }
        }

        /** Changes one rule. Tightening applies now; loosening goes through the gate. */
        fun change(c: Context, key: String, value: String, pin: String?): String {
            val r = load(c)
            val next = when (key) {
                "blockInstalls" -> r.copy(blockInstalls = value.toBoolean())
                "dnsFilter" -> r.copy(dnsFilter = value.toBoolean())
                "passesPerWeek" -> r.copy(passesPerWeek = value.toInt().coerceIn(0, 14))
                "passMinutes" -> r.copy(passMinutes = value.toInt().coerceIn(10, 240))
                "delayHours" -> r.copy(delayHours = value.toInt().coerceIn(1, 24 * 14))
                "protect" -> r.copy(protectedApps = (r.protectedApps + value).distinct())
                "unprotect" -> r.copy(protectedApps = r.protectedApps - value)
                else -> return "Unknown setting."
            }
            if (next == r) return "Nothing to change."
            if (loosens(r, next)) {
                gate(c, "setting", "$key=$value", pin)?.let { return it }
            }
            save(c, next)
            Guard.apply(c)
            return "Done."
        }

        fun loosens(a: Rules, b: Rules): Boolean =
            (a.blockInstalls && !b.blockInstalls) ||
                (a.dnsFilter && !b.dnsFilter) ||
                b.passesPerWeek > a.passesPerWeek ||
                b.passMinutes > a.passMinutes ||
                b.delayHours < a.delayHours ||
                a.protectedApps.any { it !in b.protectedApps }

        private fun applySetting(c: Context, arg: String) {
            val (key, value) = arg.split("=", limit = 2).let { it[0] to it.getOrElse(1) { "" } }
            val r = load(c)
            val next = when (key) {
                "blockInstalls" -> r.copy(blockInstalls = value.toBoolean())
                "dnsFilter" -> r.copy(dnsFilter = value.toBoolean())
                "passesPerWeek" -> r.copy(passesPerWeek = value.toInt())
                "passMinutes" -> r.copy(passMinutes = value.toInt())
                "delayHours" -> r.copy(delayHours = value.toInt())
                "unprotect" -> r.copy(protectedApps = r.protectedApps - value)
                else -> r
            }
            save(c, next)
        }

        // ---- passes ----

        /** Weeks start on Saturday at 08:00, phone time. */
        fun weekId(ms: Long): String {
            val local = Instant.ofEpochMilli(ms).atZone(ZoneId.systemDefault()).minusHours(8)
            return local.toLocalDate().with(TemporalAdjusters.previousOrSame(DayOfWeek.SATURDAY)).toString()
        }

        fun passesLeft(c: Context): Int {
            val p = Guard.prefs(c)
            val used = if (p.getString("pass_week", "") == weekId(now())) p.getInt("pass_used", 0) else 0
            return (load(c).passesPerWeek - used).coerceAtLeast(0)
        }

        fun startPass(c: Context, pin: String?): String {
            val r = load(c)
            val p = Guard.prefs(c)
            if (p.getBoolean("paused", false)) return "Paladin is paused, so everything is already off."
            if (p.getLong("pass_until", 0) > now()) return "A pass is already running."
            if (r.mode == "child" && !pinOk(c, pin)) return "A pass needs the parent PIN."
            val week = weekId(now())
            val used = if (p.getString("pass_week", "") == week) p.getInt("pass_used", 0) else 0
            if (r.mode == "self" && used >= r.passesPerWeek) return "No passes left this week. They come back Saturday at 08:00."
            val until = now() + r.passMinutes * 60_000L
            p.edit().putString("pass_week", week).putInt("pass_used", used + 1).putLong("pass_until", until).commit()
            Guard.apply(c)
            return "Pass started: everything is off for ${r.passMinutes} minutes."
        }

        /** Ending a pass or a pause is tightening, so it's always instant. */
        fun resume(c: Context): String {
            Guard.prefs(c).edit().putBoolean("paused", false).putLong("pass_until", 0).commit()
            Guard.apply(c)
            return "Everything is back on."
        }

        fun pause(c: Context, pin: String?): String {
            gate(c, "pause", "", pin)?.let { return it }
            Guard.prefs(c).edit().putBoolean("paused", true).commit()
            Guard.apply(c)
            return "Paused: everything is off until you turn it back on."
        }

        fun remove(c: Context, pin: String?): String {
            gate(c, "remove", "", pin)?.let { return it }
            Guard.remove(c)
            return "Paladin let go of this phone. You can uninstall it now."
        }

        fun askApp(c: Context, pkg: String, pin: String?): String {
            val wait = if (WEEK_APPS.any { pkg.contains(it) } && pkg != "org.cygnusx1.continuum") 7 * 24 * HOUR else null
            gate(c, "app", pkg, pin, wait)?.let { return it }
            return Guard.allow(c, pkg)
        }

        // ---- requests ----

        private fun requests(c: Context): JSONArray = JSONArray(Guard.prefs(c).getString("requests", "[]"))

        private fun saveRequests(c: Context, a: JSONArray) = Guard.prefs(c).edit().putString("requests", a.toString()).commit()

        @Synchronized
        private fun request(c: Context, kind: String, arg: String, wait: Long): Pair<JSONObject, Boolean> {
            val all = requests(c)
            for (i in 0 until all.length()) {
                val r = all.getJSONObject(i)
                if (r.optString("kind", "app") == kind && r.optString("arg", r.optString("pkg")) == arg) return r to false
            }
            val id = Guard.prefs(c).getInt("next_id", 1)
            val r = JSONObject().put("id", id).put("kind", kind).put("arg", arg).put("created", now()).put("ready", now() + wait)
            all.put(r)
            saveRequests(c, all)
            Guard.prefs(c).edit().putInt("next_id", id + 1).commit()
            return r to true
        }

        @Synchronized
        fun cancel(c: Context, id: Int) {
            val all = requests(c)
            val keep = JSONArray()
            for (i in 0 until all.length()) if (all.getJSONObject(i).getInt("id") != id) keep.put(all.getJSONObject(i))
            saveRequests(c, keep)
        }

        /** Runs a request whose wait is over. Setting changes also apply by themselves from the background. */
        fun go(c: Context, id: Int): String {
            val all = requests(c)
            for (i in 0 until all.length()) {
                val r = all.getJSONObject(i)
                if (r.getInt("id") != id) continue
                if (r.getLong("ready") > now()) return "Not yet: ${waitText(r.getLong("ready") - now())}."
                cancel(c, id)
                val arg = r.optString("arg", r.optString("pkg"))
                return when (r.optString("kind", "app")) {
                    "app" -> Guard.allow(c, arg)
                    "setting" -> {
                        applySetting(c, arg)
                        Guard.apply(c)
                        "Done."
                    }
                    "pause" -> {
                        Guard.prefs(c).edit().putBoolean("paused", true).commit()
                        Guard.apply(c)
                        "Paused: everything is off until you turn it back on."
                    }
                    "remove" -> {
                        Guard.remove(c)
                        "Paladin let go of this phone. You can uninstall it now."
                    }
                    else -> "Unknown request."
                }
            }
            return "No such request."
        }

        /** From the background: matured setting changes apply on their own, and a finished pass ends. */
        fun tick(c: Context) {
            val all = requests(c)
            var changed = false
            for (i in 0 until all.length()) {
                val r = all.getJSONObject(i)
                if (r.optString("kind") == "setting" && r.getLong("ready") <= now()) {
                    cancel(c, r.getInt("id"))
                    applySetting(c, r.getString("arg"))
                    changed = true
                }
            }
            val p = Guard.prefs(c)
            val until = p.getLong("pass_until", 0)
            if (until in 1..now()) {
                p.edit().putLong("pass_until", 0).commit()
                changed = true
            }
            if (changed) Guard.apply(c)
        }

        fun describe(c: Context, r: JSONObject): String {
            val arg = r.optString("arg", r.optString("pkg"))
            return when (r.optString("kind", "app")) {
                "app" -> "Allow ${Guard.label(c, arg)}"
                "pause" -> "Pause Paladin"
                "remove" -> "Remove Paladin"
                "setting" -> settingText(c, arg)
                else -> arg
            }
        }

        private fun settingText(c: Context, arg: String): String {
            val (key, value) = arg.split("=", limit = 2).let { it[0] to it.getOrElse(1) { "" } }
            return when (key) {
                "blockInstalls" -> if (value == "false") "Stop blocking new apps" else "Block new apps"
                "dnsFilter" -> if (value == "false") "Turn off the site filter" else "Turn on the site filter"
                "passesPerWeek" -> "$value passes a week"
                "passMinutes" -> "Passes of $value minutes"
                "delayHours" -> "Wait $value hours for changes"
                "unprotect" -> "Stop protecting ${Guard.label(c, value)}"
                else -> arg
            }
        }

        fun state(c: Context): Map<String, Any?> {
            val r = load(c)
            val p = Guard.prefs(c)
            val reqs = requests(c)
            val waiting = (0 until reqs.length()).map { i ->
                val q = reqs.getJSONObject(i)
                mapOf("id" to q.getInt("id"), "what" to describe(c, q), "ready" to q.getLong("ready"))
            }
            return mapOf(
                "owner" to Guard.owner(c),
                "setupDone" to r.setupDone,
                "mode" to r.mode,
                "on" to protectionOn(c),
                "paused" to p.getBoolean("paused", false),
                "passUntil" to p.getLong("pass_until", 0),
                "passesLeft" to passesLeft(c),
                "rules" to mapOf(
                    "blockInstalls" to r.blockInstalls,
                    "dnsFilter" to r.dnsFilter,
                    "passesPerWeek" to r.passesPerWeek,
                    "passMinutes" to r.passMinutes,
                    "delayHours" to r.delayHours,
                ),
                "protected" to r.protectedApps.map { mapOf("pkg" to it, "label" to Guard.label(c, it)) },
                "blocked" to Guard.set(c, "blocked").sorted().map { mapOf("pkg" to it, "label" to Guard.label(c, it)) },
                "requests" to waiting,
            )
        }
    }
}
