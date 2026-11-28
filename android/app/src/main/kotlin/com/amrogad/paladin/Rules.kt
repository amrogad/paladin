package com.amrogad.paladin

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject
import java.security.MessageDigest
import java.security.SecureRandom

/**
 * The phone's own rules (who the phone is for, blocking new apps, protected apps) plus the bridge to the
 * shared rules in the core (passes, time lock, site filter, pause), which sync with paired devices.
 * Making Paladin stricter applies at once. Loosening waits the time lock (for myself) or needs the parent PIN.
 */
data class Rules(
    val mode: String = "self",
    val blockInstalls: Boolean = true,
    val dnsFilter: Boolean = true,
    val passesPerWeek: Int = 4,
    val passMinutes: Int = 120,
    /** The time lock in minutes; 0 is instant. */
    val delayMinutes: Int = 24 * 60,
    /** When the week's passes come back, as weekday * 24 + hour; Monday 00:00 for a new phone. */
    val weekStart: Int = 24,
    val protectedApps: List<String> = listOf(Guard.BROWSER, "org.cygnusx1.continuum"),
    val setupDone: Boolean = false,
) {
    fun json(): JSONObject = JSONObject()
        .put("mode", mode).put("blockInstalls", blockInstalls).put("dnsFilter", dnsFilter)
        .put("passesPerWeek", passesPerWeek).put("passMinutes", passMinutes).put("delayMinutes", delayMinutes).put("weekStart", weekStart)
        .put("protectedApps", JSONArray(protectedApps)).put("setupDone", setupDone)

    companion object {
        private const val MINUTE = 60 * 1000L
        private const val HOUR = 60 * MINUTE
        private const val DAY = 24 * HOUR
        /** Settings the core keeps, by the names the app uses. */
        private val SHARED = mapOf(
            "passesPerWeek" to "passes-per-week",
            "passMinutes" to "pass-minutes",
            "delayMinutes" to "delay-minutes",
            "weekStart" to "week-start",
            "dnsFilter" to "site-filter",
        )

        /** The phone's own part, as saved. The shared numbers here are only a starting point for the core. */
        fun load(c: Context): Rules {
            val p = Guard.prefs(c)
            // Setting Paladin as owner takes the app baseline before the tour runs, so a phone set up since then
            // (owner_at) still gets the tour. One set up before that already runs with its rules: no tour.
            val text = p.getString("rules", null) ?: return Rules(setupDone = p.getBoolean("baseline", false) && !p.contains("owner_at"))
            val o = JSONObject(text)
            val apps = o.optJSONArray("protectedApps") ?: JSONArray()
            return Rules(
                mode = o.optString("mode", "self"),
                blockInstalls = o.optBoolean("blockInstalls", true),
                dnsFilter = o.optBoolean("dnsFilter", true),
                passesPerWeek = o.optInt("passesPerWeek", 4),
                passMinutes = o.optInt("passMinutes", 120),
                // Saved before 2026-11-28 in hours.
                delayMinutes = if (o.has("delayMinutes")) o.optInt("delayMinutes", 24 * 60) else o.optInt("delayHours", 24) * 60,
                weekStart = o.optInt("weekStart", 24),
                protectedApps = (0 until apps.length()).map { apps.getString(it) },
                setupDone = o.optBoolean("setupDone", false),
            )
        }

        fun save(c: Context, r: Rules) = Guard.prefs(c).edit().putString("rules", r.json().toString()).commit()

        fun now() = System.currentTimeMillis()

        fun protectionOn(c: Context): Boolean = !Core.view(c).optBoolean("off", false)

        fun siteFilterOn(c: Context): Boolean = Core.view(c).getJSONObject("settings").optBoolean("site_filter", true)

        fun delayMinutes(c: Context): Int = Core.view(c).getJSONObject("settings").let { s ->
            if (s.has("delay_minutes")) s.optInt("delay_minutes", 24 * 60) else s.optInt("delay_hours", 24) * 60
        }

        // ---- the first-run tour ----

        fun finishSetup(c: Context, chosen: Rules, pin: String?): String {
            if (load(c).setupDone) return "Paladin is already set up."
            if (chosen.mode == "child") {
                if (pin == null || pin.length < 4) return "Choose a PIN of at least 4 digits."
                setPin(c, pin)
            }
            save(c, chosen.copy(setupDone = true))
            if (!Guard.owner(c)) Guard.setup(c)
            Core.ensureOpen(c)
            // The tour's choices go straight in: a parent has just set them, so they apply as chosen.
            for ((app, core) in SHARED) {
                val v = when (app) {
                    "passesPerWeek" -> chosen.passesPerWeek
                    "passMinutes" -> chosen.passMinutes
                    "delayMinutes" -> chosen.delayMinutes
                    "weekStart" -> chosen.weekStart
                    else -> if (chosen.dnsFilter) 1 else 0
                }
                Core.run(c, "set", "$core $v", parentOk = true)
            }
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

        private fun child(c: Context) = load(c).mode == "child"

        /** On a child's phone a loosening needs the PIN. Returns the message to show, or null to go ahead. */
        private fun needPin(c: Context, pin: String?): String? =
            if (child(c) && !pinOk(c, pin)) "That needs the parent PIN." else null

        // ---- the phone's own time lock, for app and remove requests ----

        private fun gate(c: Context, kind: String, arg: String, pin: String?, wait: Long? = null): String? {
            if (child(c)) return if (pinOk(c, pin)) null else "That needs the parent PIN."
            val (req, fresh) = request(c, kind, arg, wait ?: (delayMinutes(c) * MINUTE))
            val whenText = waitText(req.getLong("ready") - now())
            return if (fresh) "Waiting: this happens $whenText. You can cancel it until then." else "Already waiting, $whenText. Asking again doesn't reset the clock."
        }

        /** Pairing hands the shared rules to another device, so it waits the time lock (or the parent PIN), then
         *  stays open for an hour. Returns the message to show, or null when pairing may go ahead. */
        fun pairGate(c: Context, pin: String?): String? {
            if (now() < Guard.prefs(c).getLong("pair_until", 0)) return null
            return gate(c, "pair", "", pin)?.let { "Pairing waits the time lock. $it" }
                ?: run {
                    // A child's phone with the right PIN: open the hour now.
                    Guard.prefs(c).edit().putLong("pair_until", now() + HOUR).commit()
                    null
                }
        }

        fun waitText(ms: Long): String {
            if (ms <= 0) return "now"
            val minutes = (ms + 59_999) / 60_000
            val d = minutes / (24 * 60)
            val h = minutes / 60 % 24
            val m = minutes % 60
            fun unit(n: Long, one: String, many: String) = "$n ${if (n == 1L) one else many}"
            return "in " + when {
                d > 0 && h > 0 -> "${unit(d, "day", "days")} ${unit(h, "hour", "hours")}"
                d > 0 -> unit(d, "day", "days")
                h > 0 && m > 0 -> "${unit(h, "hour", "hours")} $m min"
                h > 0 -> unit(h, "hour", "hours")
                else -> unit(m, "minute", "minutes")
            }
        }

        /** Changes one rule. Shared ones go to the core; the phone's own ones are handled here. */
        fun change(c: Context, key: String, value: String, pin: String?): String {
            SHARED[key]?.let { core ->
                val v = if (key == "dnsFilter") (if (value.toBoolean()) "on" else "off") else value
                val parentOk = child(c) && pinOk(c, pin)
                if (child(c) && !parentOk && sharedLoosens(c, key, value)) {
                    // A child's phone doesn't wait: without the PIN a looser value doesn't go through at all.
                    return "That needs the parent PIN."
                }
                val reply = Core.run(c, "set", "$core $v", parentOk)
                Guard.apply(c)
                return forPhone(reply)
            }
            val r = load(c)
            val next = when (key) {
                "blockInstalls" -> r.copy(blockInstalls = value.toBoolean())
                "protect" -> r.copy(protectedApps = (r.protectedApps + value).distinct())
                "unprotect" -> r.copy(protectedApps = r.protectedApps - value)
                else -> return "Unknown setting."
            }
            if (next == r) return "Nothing to change."
            val loosens = (r.blockInstalls && !next.blockInstalls) || r.protectedApps.any { it !in next.protectedApps }
            if (loosens) gate(c, "setting", "$key=$value", pin)?.let { return it }
            save(c, next)
            Guard.apply(c)
            return when (key) {
                "blockInstalls" -> if (next.blockInstalls) "New apps are blocked until you allow them." else "New apps aren't blocked any more."
                "protect" -> "${Guard.label(c, value)} is protected."
                else -> "${Guard.label(c, value)} is no longer protected."
            }
        }

        /** One protected app for another, e.g. a new browser: the new one is protected now, and the old one
         *  stops being protected only after the time lock, like any other loosening. */
        fun swapProtected(c: Context, new: String, old: String): String {
            val added = change(c, "protect", new, null)
            return "${Guard.label(c, new)}: $added ${Guard.label(c, old)}: ${change(c, "unprotect", old, null)}"
        }

        private fun sharedLoosens(c: Context, key: String, value: String): Boolean {
            val s = Core.view(c).getJSONObject("settings")
            return when (key) {
                "passesPerWeek" -> value.toInt() > s.optInt("passes_per_week")
                "passMinutes" -> value.toInt() > s.optInt("pass_minutes")
                "delayMinutes" -> value.toInt() < delayMinutes(c)
                "weekStart" -> value.toInt() != s.optInt("week_day") * 24 + s.optInt("week_hour")
                "dnsFilter" -> !value.toBoolean() && s.optBoolean("site_filter", true)
                else -> false
            }
        }

        private fun applySetting(c: Context, arg: String) {
            val (key, value) = arg.split("=", limit = 2).let { it[0] to it.getOrElse(1) { "" } }
            val r = load(c)
            val next = when (key) {
                "blockInstalls" -> r.copy(blockInstalls = value.toBoolean())
                "unprotect" -> r.copy(protectedApps = r.protectedApps - value)
                else -> r
            }
            save(c, next)
        }

        // ---- passes and pause live in the core ----

        fun startPass(c: Context, pin: String?): String {
            if (child(c) && !pinOk(c, pin)) return "A pass needs the parent PIN."
            val reply = Core.run(c, "pass", "", parentOk = child(c))
            Guard.apply(c)
            return reply
        }

        fun resume(c: Context): String {
            val reply = Core.run(c, "resume")
            Guard.apply(c)
            return reply
        }

        fun pause(c: Context, pin: String?): String {
            needPin(c, pin)?.let { return it }
            val reply = Core.run(c, "pause", "", parentOk = child(c))
            Guard.apply(c)
            return reply.replace("Then run it with 'go ", "Then tap Do it (").replace("'.", ").")
        }

        fun remove(c: Context, pin: String?): String {
            // Remove always waits at least a day.
            gate(c, "remove", "", pin, maxOf(delayMinutes(c), 24 * 60) * MINUTE)?.let { return it }
            Guard.remove(c)
            val notes = if (Notes.any(c)) " Uninstalling deletes your locked notes, so open any you still need first." else ""
            return "Paladin let go of this phone. You can uninstall it now.$notes"
        }

        fun askApp(c: Context, pkg: String, pin: String?): String {
            // An app one of the person's own rules covers waits that rule, or the time lock when that's longer.
            val hours = Guard.ruleHours(c, pkg)
            if (hours >= Guard.NEVER) return "No. Your own rule says ${Guard.label(c, pkg)} never unblocks."
            val wait = if (hours > 0) maxOf(hours * HOUR, delayMinutes(c) * MINUTE) else null
            gate(c, "app", pkg, pin, wait)?.let { return it }
            return Guard.allow(c, pkg)
        }

        /** One of the person's own rules, like ("app:snapchat", "7d") or ("site:example.com", "never"). Kept in
         *  the shared rules, so paired devices follow it too. A new or longer rule applies now; removing or
         *  shortening one waits as long as the rule itself, or needs the parent PIN on a child's phone. */
        fun rule(c: Context, name: String, wait: String, pin: String?): String {
            val parentOk = child(c) && pinOk(c, pin)
            if (child(c) && !parentOk && ruleLoosens(c, name, wait)) return "That needs the parent PIN."
            val reply = forPhone(Core.run(c, "set", "rule:${name.trim()} ${wait.trim()}", parentOk))
            Guard.apply(c)
            // Without device owner Paladin can't hide apps or set the browser's blocked pages.
            return if (Guard.owner(c)) reply else "$reply On this phone's setup, rules follow your other devices but don't block apps or sites here."
        }

        /** Whether one of the person's rules stays in force during passes. On applies now; off waits as long as
         *  removing the rule, or needs the parent PIN on a child's phone. */
        fun keep(c: Context, name: String, on: Boolean, pin: String?): String {
            val value = if (on) "on" else "off"
            val parentOk = child(c) && pinOk(c, pin)
            if (child(c) && !parentOk && Core.run(c, "rule-loosens", "keep:${name.trim()} $value") != "no") return "That needs the parent PIN."
            val reply = forPhone(Core.run(c, "set", "keep:${name.trim()} $value", parentOk))
            Guard.apply(c)
            return reply
        }

        /** The shared rules name requests for the computer's 'paladin cancel'; here they're in the Pending tab. */
        private fun forPhone(reply: String): String = reply
            .replace(Regex("Cancel it with request \\S+\\."), "You can cancel it in Pending.")
            .replace(Regex("Already waiting: request \\S+, applies in (.+)\\."), "Already waiting, \$1 left.")

        /** The core reads the name and wait the same way it applies them; anything it can't read counts as loosening. */
        private fun ruleLoosens(c: Context, name: String, wait: String): Boolean =
            Core.run(c, "rule-loosens", "rule:${name.trim()} ${wait.trim()}") != "no"

        // ---- the phone's own requests ----

        private fun requests(c: Context): JSONArray = JSONArray(Guard.prefs(c).getString("requests", "[]"))

        private fun saveRequests(c: Context, a: JSONArray) = Guard.prefs(c).edit().putString("requests", a.toString()).commit()

        @Synchronized
        private fun request(c: Context, kind: String, arg: String, wait: Long): Pair<JSONObject, Boolean> {
            val all = requests(c)
            for (i in 0 until all.length()) {
                val r = all.getJSONObject(i)
                if (r.optString("kind", "app") == kind && r.optString("arg", r.optString("pkg")) == arg) {
                    // A rule added since the request makes it wait longer; the answer says so.
                    val ready = r.optLong("created", now()) + wait
                    if (ready > r.getLong("ready")) {
                        r.put("ready", ready)
                        saveRequests(c, all)
                    }
                    return r to false
                }
            }
            val id = Guard.prefs(c).getInt("next_id", 1)
            val r = JSONObject().put("id", id).put("kind", kind).put("arg", arg).put("created", now()).put("ready", now() + wait)
            all.put(r)
            saveRequests(c, all)
            Guard.prefs(c).edit().putInt("next_id", id + 1).commit()
            return r to true
        }

        @Synchronized
        private fun cancelLocal(c: Context, id: Int) {
            val all = requests(c)
            val keep = JSONArray()
            for (i in 0 until all.length()) if (all.getJSONObject(i).getInt("id") != id) keep.put(all.getJSONObject(i))
            saveRequests(c, keep)
        }

        /** The approval key, as a SHA-256. With it, an app that was checked and isn't adult is allowed at once
         *  (not adult means instant). Browsers and apps under the person's own rules still wait. */
        private const val APPROVE_HASH = "90b1ca3b5704bc57fd9141204015271d8a66e4570b95bedeb6b9003b54f8cfb4"

        fun approve(c: Context, pkg: String, key: String): String {
            val h = MessageDigest.getInstance("SHA-256").digest(key.toByteArray()).joinToString("") { "%02x".format(it) }
            if (h != APPROVE_HASH) return "Wrong key."
            if (Guard.browser(pkg)) return "A browser waits the time lock."
            // An allow for an app that isn't there yet gets tidied away before it's installed.
            if (!Guard.installed(c, pkg)) return "Install ${Guard.label(c, pkg)} first, then it can be approved."
            if (Guard.ruleHours(c, pkg) > 0) return "Your own rule covers ${Guard.label(c, pkg)}, so it waits."
            val all = requests(c)
            for (i in 0 until all.length()) {
                val r = all.getJSONObject(i)
                if (r.optString("kind", "app") == "app" && r.optString("arg", r.optString("pkg")) == pkg) cancelLocal(c, r.getInt("id"))
            }
            return Guard.allow(c, pkg)
        }

        /** Number ids are the phone's own requests; short ids starting with a letter belong to the shared rules. */
        fun cancel(c: Context, id: String): String {
            if (id.startsWith("note:")) return Notes.close(c, id.removePrefix("note:").toIntOrNull() ?: return "No such note.")
            val n = id.toIntOrNull() ?: return Core.run(c, "cancel", id)
            cancelLocal(c, n)
            return "Cancelled."
        }

        fun go(c: Context, id: String): String {
            val n = id.toIntOrNull()
            if (n == null) {
                val reply = Core.run(c, "go", id)
                Guard.apply(c)
                return reply
            }
            val all = requests(c)
            for (i in 0 until all.length()) {
                val r = all.getJSONObject(i)
                if (r.getInt("id") != n) continue
                if (r.getLong("ready") > now()) return "Not yet: ${waitText(r.getLong("ready") - now())}."
                if (r.optString("kind") == "remove" && r.getLong("ready") + DAY < now()) {
                    cancelLocal(c, n)
                    return "That request sat ready for over a day, so it lapsed. Ask again if you still want it."
                }
                val arg = r.optString("arg", r.optString("pkg"))
                if (r.optString("kind", "app") == "app") heldByRule(c, r, arg)?.let { return it }
                cancelLocal(c, n)
                return when (r.optString("kind", "app")) {
                    "app" -> Guard.allow(c, arg)
                    "setting" -> {
                        applySetting(c, arg)
                        Guard.apply(c)
                        "Done."
                    }
                    "remove" -> {
                        if (Guard.owner(c)) Guard.remove(c) else Standard.release(c)
                        "Paladin let go of this phone. You can uninstall it now."
                    }
                    "pair" -> {
                        Guard.prefs(c).edit().putLong("pair_until", now() + HOUR).commit()
                        "Pairing is open for the next hour."
                    }
                    else -> "Unknown request."
                }
            }
            return "No such request."
        }

        /** A rule made after an app request still holds: the request waits the rule from when it was asked, and
         *  a never rule drops it. Returns what to say, or null when the app may be allowed. */
        private fun heldByRule(c: Context, r: JSONObject, pkg: String): String? {
            if (child(c)) return null
            val hours = Guard.ruleHours(c, pkg)
            if (hours >= Guard.NEVER) {
                cancelLocal(c, r.getInt("id"))
                return "No. Your own rule says ${Guard.label(c, pkg)} never unblocks."
            }
            val ready = r.optLong("created", 0) + hours * HOUR
            if (hours == 0L || ready <= now()) return null
            val all = requests(c)
            for (i in 0 until all.length()) {
                val q = all.getJSONObject(i)
                if (q.getInt("id") == r.getInt("id")) q.put("ready", maxOf(q.getLong("ready"), ready))
            }
            saveRequests(c, all)
            return "Not yet: your own rule for ${Guard.label(c, pkg)} makes it wait longer, ${waitText(ready - now())}."
        }

        /** From the background: the phone's own matured setting changes apply on their own. */
        fun tick(c: Context) {
            val all = requests(c)
            var changed = false
            for (i in 0 until all.length()) {
                val r = all.getJSONObject(i)
                if (r.optString("kind") == "setting" && r.getLong("ready") <= now()) {
                    cancelLocal(c, r.getInt("id"))
                    applySetting(c, r.getString("arg"))
                    changed = true
                } else if (r.optString("kind") == "remove" && r.getLong("ready") + DAY < now()) {
                    // A ready Remove doesn't sit around for a bad night.
                    cancelLocal(c, r.getInt("id"))
                }
            }
            val on = protectionOn(c)
            val p = Guard.prefs(c)
            if (Core.changed() || on != p.getBoolean("last_on", true)) changed = true
            p.edit().putBoolean("last_on", on).apply()
            if (changed) Guard.apply(c)
        }

        private fun describe(c: Context, r: JSONObject): String {
            val arg = r.optString("arg", r.optString("pkg"))
            return when (r.optString("kind", "app")) {
                "app" -> "Allow ${Guard.label(c, arg)}"
                "remove" -> "Remove Paladin"
                "pair" -> "Pair a device"
                "setting" -> {
                    val (key, value) = arg.split("=", limit = 2).let { it[0] to it.getOrElse(1) { "" } }
                    when (key) {
                        "blockInstalls" -> if (value == "false") "Stop blocking new apps" else "Block new apps"
                        "unprotect" -> "Stop protecting ${Guard.label(c, value)}"
                        else -> arg
                    }
                }
                else -> arg
            }
        }

        /** What isn't working, checked now, in plain words. Empty means everything is really on. */
        fun problems(c: Context, v: org.json.JSONObject): List<String> {
            val out = mutableListOf<String>()
            if (!Guard.owner(c)) return Standard.problems(c, v)
            if (v.optBoolean("off", false)) return out
            if (v.optBoolean("broken", false)) out += "Paladin's shared rules didn't open, so it uses its strictest settings until they do."
            if (siteFilterOn(c)) {
                val host = Guard.dpm(c).getGlobalPrivateDnsHost(Guard.admin(c))
                if (host != Guard.DNS && host != Guard.BACKUP_DNS) out += "The site filter (Private DNS) isn't set right now. Paladin puts it back within a minute."
            }
            if (!Guard.watchRunning()) out += "Paladin's guard isn't running. It restarts by itself within 15 minutes, or when you reopen Paladin."
            return out
        }

        fun state(c: Context): Map<String, Any?> {
            val r = load(c)
            val v = Core.view(c)
            val s = v.getJSONObject("settings")
            val reqs = requests(c)
            val waiting = (0 until reqs.length()).map { i ->
                val q = reqs.getJSONObject(i)
                mapOf<String, Any>("id" to q.getInt("id").toString(), "what" to describe(c, q), "ready" to q.getLong("ready"), "created" to q.optLong("created", 0), "auto" to false)
            }.toMutableList()
            val shared = v.getJSONArray("requests")
            for (i in 0 until shared.length()) {
                val q = shared.getJSONObject(i)
                val what = q.getString("what").replaceFirstChar { it.uppercase() }
                waiting.add(mapOf("id" to q.getString("id"), "what" to what, "ready" to q.getLong("ready") * 1000, "auto" to q.getBoolean("auto")))
            }
            waiting.addAll(Notes.waiting(c))
            val kept = Guard.keptRules(c).keys
            return mapOf(
                "problems" to problems(c, v),
                "owner" to Guard.owner(c),
                "tier" to if (Guard.owner(c)) "strong" else "standard",
                "standard" to Standard.state(c),
                "setupDone" to r.setupDone,
                "mode" to r.mode,
                "on" to !v.optBoolean("off", false),
                "paused" to v.optBoolean("paused", false),
                "passUntil" to v.optLong("passUntil", 0) * 1000,
                "passesLeft" to v.optInt("passesLeft", 0),
                "paired" to v.optBoolean("paired", false),
                "peers" to v.optInt("peers", 0),
                "devices" to (v.optJSONArray("devices") ?: org.json.JSONArray()).let { arr ->
                    (0 until arr.length()).map { i ->
                        val d = arr.getJSONObject(i)
                        mapOf("name" to d.optString("name"), "ago" to (if (d.isNull("ago")) null else d.optInt("ago")))
                    }
                },
                "rules" to mapOf(
                    "blockInstalls" to r.blockInstalls,
                    "dnsFilter" to s.optBoolean("site_filter", true),
                    "passesPerWeek" to s.optInt("passes_per_week", 4),
                    "passMinutes" to s.optInt("pass_minutes", 120),
                    "delayMinutes" to (if (s.has("delay_minutes")) s.optInt("delay_minutes", 24 * 60) else s.optInt("delay_hours", 24) * 60),
                    "weekStart" to s.optInt("week_day", 1) * 24 + s.optInt("week_hour", 0),
                ),
                "protected" to r.protectedApps.map { mapOf("pkg" to it, "label" to Guard.label(c, it)) },
                "trusted" to Guard.trustedApps(c).map { mapOf("pkg" to it, "label" to Guard.label(c, it)) },
                "customRules" to Guard.customRules(c).toSortedMap().map { (k, h) ->
                    val (kind, name) = k.split(":", limit = 2).let { it[0] to it.getOrElse(1) { "" } }
                    mapOf("kind" to kind, "name" to name, "hours" to h, "keep" to (k in kept))
                },
                "blocked" to Guard.set(c, "blocked").sorted().map { mapOf("pkg" to it, "label" to Guard.label(c, it)) },
                "notesBroken" to (Notes.list(c) == null),
                "notes" to (Notes.list(c) ?: JSONArray()).let { a ->
                    (0 until a.length()).map { i ->
                        val o = a.getJSONObject(i)
                        mapOf("id" to o.getInt("id"), "title" to o.optString("title"), "hours" to o.optInt("hours"), "state" to o.optString("state"), "until" to o.optLong("until") * 1000)
                    }
                },
                "requests" to waiting,
            )
        }
    }
}
