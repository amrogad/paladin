package com.amrogad.paladin

import android.content.Context
import com.amrogad.paladin.core.RULE_MAX_HOURS
import org.json.JSONArray
import org.json.JSONObject
import java.security.MessageDigest
import java.security.SecureRandom

/** Reads the shared rules' own words for a change that waited ("remove the rule for the app Snapchat") into what
 *  kind of change it was and what it names ("app:Snapchat", or a package name). */
internal fun readDone(what: String): Pair<String, String?> {
    Regex("^stop protecting (\\S+)$").find(what)?.let { return "unprotected" to it.groupValues[1] }
    Regex("^allow (\\S+)$").find(what)?.let { return "allowed" to it.groupValues[1] }
    Regex("^remove the rule for the (app|site) (.+)$").find(what)?.let { return "rule_gone" to "${it.groupValues[1]}:${it.groupValues[2]}" }
    Regex("^the (app|site) (.+) waits .+ to unblock$").find(what)?.let { return "rule_shorter" to "${it.groupValues[1]}:${it.groupValues[2]}" }
    Regex("^passes lift the rule for the (app|site) (.+)$").find(what)?.let { return "rule_pause" to "${it.groupValues[1]}:${it.groupValues[2]}" }
    return when {
        what.isBlank() -> "unknown" to null
        what == "site filter off" -> "filter_off" to null
        what == "stop blocking new apps" -> "installs_off" to null
        what == "an instant time lock" || what.startsWith("a time lock of ") -> "lock_shorter" to null
        else -> "other" to null
    }
}

/**
 * The phone's own rules (who the phone is for, blocking new apps, protected apps) plus the bridge to the
 * shared rules in the core (time lock, site filter, pause), which sync with paired devices.
 * Making Paladin stricter applies at once. Loosening waits the time lock (for myself) or needs the parent PIN.
 * A parent's phone blocks nothing itself; it manages the children's phones it's paired with.
 */
data class Rules(
    /** "self" (for its owner), "child" or "parent". */
    val mode: String = "self",
    val blockInstalls: Boolean = true,
    val dnsFilter: Boolean = true,
    /** The time lock in minutes; 0 is instant. */
    val delayMinutes: Int = 24 * 60,
    val protectedApps: List<String> = listOf(Guard.BROWSER, "org.cygnusx1.continuum"),
    val setupDone: Boolean = false,
    /** The filtering DNS the phone's Private DNS points at while the adult filter is on. */
    val dnsHost: String = Dns.RECOMMENDED,
) {
    fun json(): JSONObject = JSONObject()
        .put("mode", mode).put("blockInstalls", blockInstalls).put("dnsFilter", dnsFilter)
        .put("delayMinutes", delayMinutes)
        .put("protectedApps", JSONArray(protectedApps)).put("setupDone", setupDone).put("dnsHost", dnsHost)

    companion object {
        private const val MINUTE = 60 * 1000L
        private const val HOUR = 60 * MINUTE
        private const val DAY = 24 * HOUR
        /** Settings the core keeps, by the names the app uses. */
        private val SHARED = mapOf(
            "delayMinutes" to "delay-minutes",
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
                // Saved before 2026-11-28 in hours.
                delayMinutes = if (o.has("delayMinutes")) o.optInt("delayMinutes", 24 * 60) else o.optInt("delayHours", 24) * 60,
                protectedApps = (0 until apps.length()).map { apps.getString(it) },
                setupDone = o.optBoolean("setupDone", false),
                dnsHost = o.optString("dnsHost", "").takeIf { Dns.valid(it) } ?: Dns.RECOMMENDED,
            )
        }

        /** 0.8.0 builds set the owner's own Private DNS over adb, outside the rules. That host becomes the
         *  phone's DNS filter, once. */
        fun takeOwnDns(c: Context) {
            val p = Guard.prefs(c)
            val host = p.getString("own_dns", null) ?: return
            if (Dns.valid(host)) save(c, load(c).copy(dnsHost = host))
            p.edit().remove("own_dns").remove("own_dns_apps").commit()
        }

        fun save(c: Context, r: Rules) = Guard.prefs(c).edit().putString("rules", r.json().toString()).commit()

        fun now() = System.currentTimeMillis()

        fun protectionOn(c: Context): Boolean = !parent(c) && !Core.view(c).optBoolean("off", false)

        private fun parent(c: Context) = load(c).mode == "parent"

        fun siteFilterOn(c: Context): Boolean = Core.view(c).getJSONObject("settings").optBoolean("site_filter", true)

        /** On a child's phone these are in the shared rules, where its parents manage them; elsewhere they're the
         *  phone's own. */
        fun blockInstalls(c: Context): Boolean =
            if (child(c)) Core.view(c).getJSONObject("settings").optBoolean("block_installs", true) else load(c).blockInstalls

        fun protectedApps(c: Context): List<String> = if (child(c)) texts(Core.view(c).getJSONObject("settings").optJSONArray("protect")) else load(c).protectedApps

        /** A child's phone set up before these moved into its shared rules kept them on the phone. They move over
         *  once, as they were, so updating never changes what's blocked. */
        fun moveChildSettings(c: Context) {
            val p = Guard.prefs(c)
            if (!child(c) || p.getBoolean("child_settings_moved", false)) return
            val r = load(c)
            Core.run(c, "set", "block-installs ${if (r.blockInstalls) "on" else "off"}", parentOk = true)
            for (pkg in r.protectedApps) Core.run(c, "set", "protect:$pkg on", parentOk = true)
            p.edit().putBoolean("child_settings_moved", true).commit()
        }

        /** Apps a parent allowed on this child's phone. */
        fun parentAllowed(c: Context): List<String> = if (child(c)) texts(Core.view(c).getJSONObject("settings").optJSONArray("allow")) else emptyList()

        private fun texts(a: JSONArray?): List<String> = if (a == null) emptyList() else (0 until a.length()).map { a.getString(it) }

        fun delayMinutes(c: Context): Int = Core.view(c).getJSONObject("settings").let { s ->
            if (s.has("delay_minutes")) s.optInt("delay_minutes", 24 * 60) else s.optInt("delay_hours", 24) * 60
        }

        // ---- the first-run tour ----

        /** A typed DNS becomes the adult filter only if it blocks adult sites: null when it does, else why not. */
        fun dnsRefused(host: String): String? = when (DnsCheck.checkOffMain(host)) {
            DnsCheck.Verdict.BLOCKS -> null
            DnsCheck.Verdict.OPEN -> "That DNS doesn't block adult sites, so it can't be the adult filter. Pick one from the list, or another DNS that blocks them."
            DnsCheck.Verdict.UNREACHABLE -> "Paladin couldn't reach that DNS to check it. Check the name and the connection, then try again."
        }

        /** [allowApps]: apps the setup's list unchecked, which go on the allowed list; [browser]: the browser picked
         *  to open links. Both apply at once, since nothing is protected before the setup ends. */
        fun finishSetup(c: Context, chosen: Rules, pin: String?, allowApps: List<String> = emptyList(), browser: String? = null): String {
            if (load(c).setupDone) return "Paladin is already set up."
            if (!Dns.valid(chosen.dnsHost)) return "That isn't a DNS address. It looks like dns.example.com."
            if (chosen.mode != "parent" && chosen.dnsFilter && chosen.dnsHost !in Dns.SAFE) dnsRefused(chosen.dnsHost)?.let { return it }
            if (chosen.mode == "child") {
                if (pin == null || pin.length < 4) return "Choose a PIN of at least 4 digits."
                setPin(c, pin)
            }
            if (chosen.mode == "parent") {
                // Nothing to protect here: the phone only manages the children's phones it pairs with.
                save(c, chosen.copy(setupDone = true))
                Core.ensureOpen(c)
                return "Paladin is on."
            }
            save(c, chosen.copy(setupDone = true))
            // A phone that was let go and is set up again protects itself again.
            Guard.prefs(c).edit().remove("released").commit()
            if (!Guard.owner(c)) Guard.setup(c)
            Core.ensureOpen(c)
            // The tour's choices go straight in when the rules are this phone's alone: someone has just set them.
            // Rules shared with another phone follow the usual way, so a setup can't loosen that phone at once.
            val alone = Core.view(c).optInt("peers", 0) == 0
            for ((app, core) in SHARED) {
                val v = if (app == "delayMinutes") chosen.delayMinutes else if (chosen.dnsFilter) 1 else 0
                Core.run(c, "set", "$core $v", parentOk = alone)
            }
            // A child's phone keeps these in its shared rules, so its parents can change them.
            if (chosen.mode == "child") {
                Core.run(c, "set", "block-installs ${if (chosen.blockInstalls) "on" else "off"}", parentOk = alone)
                for (pkg in chosen.protectedApps) Core.run(c, "set", "protect:$pkg on", parentOk = alone)
                Guard.prefs(c).edit().putBoolean("child_settings_moved", true).commit()
            }
            // Back from a parent's phone that was paused when it stopped protecting itself.
            if (alone && Core.view(c).optBoolean("paused", false)) Core.run(c, "resume")
            noPasses(c)
            if (Guard.owner(c)) {
                for (pkg in allowApps) if (alone) Guard.listAdd(c, pkg) else allowApp(c, pkg, pin)
                browser?.let { Guard.setBrowser(c, it) }
            }
            Guard.apply(c)
            return "Paladin is on."
        }

        /** A parent's phone starts protecting itself too: the setup tour runs again, as "Me". Stricter, so at once. */
        fun useForMyself(c: Context): String {
            if (!parent(c)) return "This phone is already protected."
            save(c, load(c).copy(setupDone = false))
            return "ok"
        }

        /** A phone that manages children's phones stops protecting itself and keeps managing them. Only while
         *  paused, since the pause already waited the time lock. It leaves its own phones' rules too. */
        fun stopProtecting(c: Context): String {
            val r = load(c)
            if (r.mode != "self") return "Only a phone set up for yourself can do that."
            if (!Core.view(c).optBoolean("paused", false)) return "Pause Paladin first. Once it's paused, this phone can stop protecting itself."
            if (Guard.owner(c)) {
                Guard.remove(c)
            } else {
                Standard.release(c)
                c.stopService(android.content.Intent(c, Watch::class.java))
            }
            Core.run(c, "unpair")
            save(c, r.copy(mode = "parent"))
            return "This phone isn't protected any more. It still manages your children's phones."
        }

        // ---- a child's phone, managed from here ----

        /** Changes a child's rules from the parent's phone: it applies at once, as the PIN does on the child's
         *  phone, and reaches that phone over Wi-Fi. */
        fun kid(c: Context, group: String, action: String, value: String): String {
            val v = value.trim()
            fun named(reply: String) = reply.replace(v, kidLabels(c, group)[v] ?: AppNames.guess(v))
            return when (action) {
                "siteFilter" -> Core.forKid(c, group, "set", "site-filter ${if (v.toBoolean()) "on" else "off"}")
                "blockInstalls" -> Core.forKid(c, group, "set", "block-installs ${if (v.toBoolean()) "on" else "off"}")
                "rule" -> blocked(Core.forKid(c, group, "set", "rule:$v"))
                "protect" -> named(Core.forKid(c, group, "set", "protect:$v on"))
                "unprotect" -> named(Core.forKid(c, group, "set", "protect:$v off"))
                "allow" -> named(Core.forKid(c, group, "set", "allow:$v on")).let { if (it.endsWith("is allowed.")) "$it It shows on that phone when the two sync." else it }
                "pause" -> Core.forKid(c, group, "pause")
                "resume" -> Core.forKid(c, group, "resume")
                else -> "Unknown setting."
            }
        }

        /** On a child's phone a rule has no wait (unblocking needs the PIN), so "never unblocks" would mislead. */
        private fun blocked(reply: String): String = reply.replace(Regex("^(.+) now never unblocks\\.$"), "$1 is blocked.")

        /** App names on a child's phone, from its last report. */
        private fun kidLabels(c: Context, group: String): Map<String, String> {
            val r = Core.kidReport(c, group) ?: return emptyMap()
            val out = HashMap<String, String>()
            for (key in listOf("apps", "blocked")) {
                val a = r.optJSONArray(key) ?: continue
                for (i in 0 until a.length()) a.optJSONObject(i)?.let { o -> out[o.optString("pkg")] = o.optString("label") }
            }
            return out
        }

        private var reportCache: Pair<Long, JSONObject>? = null

        /** What a child's phone tells the phones that manage it: its apps by name, the apps hidden on it and what
         *  isn't working. Never what it browses. Kept for a minute, since sync asks often. */
        @Synchronized
        fun report(c: Context): JSONObject? {
            if (!child(c)) return null
            reportCache?.let { (at, r) -> if (now() - at < MINUTE) return r }
            fun apps(list: List<Map<String, Any>>) = JSONArray().also { a -> list.forEach { a.put(JSONObject(it)) } }
            val r = JSONObject()
                .put("apps", apps(Guard.launchable(c)))
                .put("blocked", apps(blockedApps(c)))
                .put("problems", JSONArray(problems(c, Core.view(c))))
                .put("owner", Guard.owner(c))
            reportCache = now() to r
            return r
        }

        /** A child's phone managed from here, in the same shape as [state], from the copy of its rules and its last
         *  report. Everything changed here applies at once. */
        fun kidState(c: Context, group: String): Map<String, Any?> {
            val v = JSONObject(Core.forKid(c, group, "view"))
            val s = v.getJSONObject("settings")
            val report = Core.kidReport(c, group)
            val labels = kidLabels(c, group)
            fun app(pkg: String) = mapOf("pkg" to pkg, "label" to (labels[pkg] ?: AppNames.guess(pkg)))
            val allowed = texts(s.optJSONArray("allow")).toSet()
            val list = v.optJSONArray("devices")?.let { a -> (0 until a.length()).map { a.getJSONObject(it) } } ?: emptyList()
            val phone = list.firstOrNull { it.optString("role") == "child" } ?: list.firstOrNull()
            val rules = s.optJSONObject("rules") ?: JSONObject()
            return mapOf(
                "group" to group,
                "phone" to phone?.let { device(it) },
                // When the last report came, in milliseconds; null before the first.
                "heard" to report?.optLong("heard")?.let { it * 1000 },
                "apps" to (report?.optJSONArray("apps")?.let { a -> (0 until a.length()).mapNotNull { a.optJSONObject(it)?.optString("pkg") }.map(::app) } ?: emptyList()),
                "setupDone" to true,
                "mode" to "managed",
                "owner" to (report?.optBoolean("owner", true) ?: true),
                "standard" to emptyMap<String, Any>(),
                "problems" to (report?.optJSONArray("problems")?.let { texts(it) } ?: emptyList()),
                "shieldOff" to false,
                "on" to !v.optBoolean("off", false),
                "paused" to v.optBoolean("paused", false),
                "passUntil" to 0,
                "paired" to true,
                "peers" to v.optInt("peers", 0),
                "devices" to emptyList<Any>(),
                "children" to emptyList<Any>(),
                "pairOpen" to false,
                "rules" to mapOf(
                    "blockInstalls" to s.optBoolean("block_installs", true),
                    "dnsFilter" to s.optBoolean("site_filter", true),
                    "delayMinutes" to 0,
                ),
                "protected" to texts(s.optJSONArray("protect")).map(::app),
                "allowList" to emptyList<Any>(),
                "customRules" to rules.keys().asSequence().filter { !it.startsWith("word:") }.sorted().map { k ->
                    val (kind, name) = k.split(":", limit = 2).let { it[0] to it.getOrElse(1) { "" } }
                    mapOf("kind" to kind, "name" to name, "hours" to rules.optLong(k), "label" to ruleLabel(c, kind, name) { labels[it] ?: AppNames.guess(it) })
                }.toList(),
                // An allow sent from here shows at once, before the child's phone reports back.
                "blocked" to (report?.optJSONArray("blocked")?.let { a -> (0 until a.length()).mapNotNull { a.optJSONObject(it) } } ?: emptyList())
                    .filter { it.optString("pkg") !in allowed }.map { app(it.optString("pkg")) + ("ruled" to it.optBoolean("ruled")) + ("browser" to it.optBoolean("browser")) + ("vpn" to it.optBoolean("vpn")) },
                "notesBroken" to false,
                "notes" to emptyList<Any>(),
                "requests" to emptyList<Any>(),
            )
        }

        /** Asks to pair another of the owner's own phones: that shares the rules, so it waits the time lock. */
        fun askPairOwn(c: Context, pin: String?): String = when {
            parent(c) -> "A parent's phone pairs with children's phones only."
            child(c) -> pairGate(c, pin) ?: "Pairing is open for the next hour."
            pairOpen(c) -> "Pairing your own phones is open ${waitText(Guard.prefs(c).getLong("pair_until", 0) - now()).replaceFirst("in ", "for ")}."
            else -> pairGate(c, pin) ?: "Pairing your own phones is open for the next hour."
        }

        private fun hash(pin: String, salt: String): String =
            MessageDigest.getInstance("SHA-256").digest("$salt:$pin".toByteArray()).joinToString("") { "%02x".format(it) }

        private fun setPin(c: Context, pin: String) {
            val salt = ByteArray(16).also { SecureRandom().nextBytes(it) }.joinToString("") { "%02x".format(it) }
            Guard.prefs(c).edit().putString("pin_salt", salt).putString("pin_hash", hash(pin, salt)).commit()
        }

        /** A child's phone: the parent PIN changes with the current one. */
        fun changePin(c: Context, current: String?, next: String?): String {
            if (!child(c) || !pinOk(c, current)) return "That needs the parent PIN."
            if (next == null || next.length < 4 || !next.all { it.isDigit() }) return "Choose a PIN of at least 4 digits."
            setPin(c, next)
            return "The parent PIN is changed."
        }

        /** Whether the tour's pages show each time Paladin opens. Off until someone turns it on. */
        fun tourAtStart(c: Context): Boolean = Guard.prefs(c).getBoolean("tour_at_start", false)

        fun setTourAtStart(c: Context, on: Boolean) = Guard.prefs(c).edit().putBoolean("tour_at_start", on).commit()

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
            // A child's phone asks for the PIN, which has nothing to do with the time lock.
            return gate(c, "pair", "", pin)?.let { if (child(c)) it else "Pairing waits the time lock. $it" }
                ?: run {
                    // A child's phone with the right PIN: open the hour now.
                    Guard.prefs(c).edit().putLong("pair_until", now() + HOUR).commit()
                    null
                }
        }

        /** Whether this phone may share its own rules with another of its own phones now: a phone for its owner,
         *  once its pairing request waited the time lock. */
        fun pairOpen(c: Context): Boolean = load(c).mode == "self" && now() < Guard.prefs(c).getLong("pair_until", 0)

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
            if (child(c) && key in setOf("blockInstalls", "protect", "unprotect")) {
                val (name, v) = when (key) {
                    "blockInstalls" -> "block-installs" to if (value.toBoolean()) "on" else "off"
                    "protect" -> "protect:$value" to "on"
                    else -> "protect:$value" to "off"
                }
                val parentOk = pinOk(c, pin)
                if (!parentOk && Core.run(c, "rule-loosens", "$name $v") != "no") return "That needs the parent PIN."
                val reply = Core.run(c, "set", "$name $v", parentOk)
                Guard.apply(c)
                return if (key == "blockInstalls") reply else reply.replace(value, Guard.label(c, value))
            }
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
            val host = value.trim().lowercase()
            if (key == "dnsHost" && !Dns.valid(host)) return "That isn't a DNS address. It looks like dns.example.com."
            val next = when (key) {
                "blockInstalls" -> r.copy(blockInstalls = value.toBoolean())
                "protect" -> r.copy(protectedApps = (r.protectedApps + value).distinct())
                "unprotect" -> r.copy(protectedApps = r.protectedApps - value)
                "dnsHost" -> r.copy(dnsHost = host)
                else -> return "Unknown setting."
            }
            if (next == r) return "Nothing to change."
            if (key == "dnsHost" && host !in Dns.SAFE) dnsRefused(host)?.let { return it }
            // A typed DNS that blocks adult sites may still block less than the one in use, so a change to one
            // waits; one of the safe filters applies at once, so a filter that stops answering can be swapped
            // right away. A child's phone needs the PIN for any change, since its parent may have picked a
            // stricter one.
            val loosens = (r.blockInstalls && !next.blockInstalls) || r.protectedApps.any { it !in next.protectedApps } ||
                (key == "dnsHost" && (child(c) || host !in Dns.SAFE))
            if (loosens) gate(c, "setting", "$key=${if (key == "dnsHost") host else value}", pin)?.let { return it }
            save(c, next)
            Guard.apply(c)
            return when (key) {
                "blockInstalls" -> if (next.blockInstalls) "New apps are blocked until you allow them." else "New apps aren't blocked any more."
                "protect" -> "${Guard.label(c, value)} is protected."
                "dnsHost" -> "The DNS filter is $host now."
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
                "delayMinutes" -> value.toInt() < delayMinutes(c)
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
                "dnsHost" -> if (Dns.valid(value)) r.copy(dnsHost = value) else r
                else -> r
            }
            save(c, next)
        }

        // ---- pause lives in the core ----

        /** The app has no passes. The shared rules still know them, so they're held at none a week; fewer is
         *  stricter, so this applies at once, and a raise from a paired phone gets set back the same way. */
        fun noPasses(c: Context) {
            if (Core.view(c).getJSONObject("settings").optLong("passes_per_week", 0) > 0) Core.run(c, "set", "passes-per-week 0")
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

        /** Removing works only while paused: the pause already waited the time lock, so it goes at once, unless a
         *  block stays on during pauses: then removing waits the longest of those, so it can't free them early. A
         *  parent's phone protects nothing, so it can go any time. */
        fun remove(c: Context, pin: String?): String {
            if (!parent(c) && !Core.view(c).optBoolean("paused", false)) return "Pause Paladin first. Once it's paused, you can remove it."
            needPin(c, pin)?.let { return it }
            val kept = if (parent(c) || child(c)) 0L else Guard.keptRules(c).values.maxOrNull()?.coerceAtMost(RULE_MAX_HOURS) ?: 0L
            if (kept > 0) gate(c, "remove", "", pin, kept * HOUR)?.let { return it }
            if (Guard.owner(c)) Guard.remove(c) else Standard.release(c)
            val notes = if (Notes.any(c)) " Uninstalling deletes your locked notes, so open any you still need first." else ""
            return "Paladin stopped protecting this phone. You can uninstall it now.$notes"
        }

        fun askApp(c: Context, pkg: String, pin: String?): String {
            // An app one of the person's own rules covers waits that rule, or the time lock when that's longer.
            val hours = Guard.ruleHours(c, pkg)
            if (hours >= Guard.NEVER) return "No. Your own rule says ${Guard.label(c, pkg)} never unblocks."
            val wait = if (hours > 0) maxOf(hours * HOUR, delayMinutes(c) * MINUTE) else null
            gate(c, "app", pkg, pin, wait)?.let { return it }
            return Guard.allow(c, pkg)
        }

        /** Puts an app on the allowed list. An app that's on the phone and allowed goes on at once; one that's
         *  blocked, or not installed yet, waits like unblocking it (once), since it will pass the moment it lands. */
        fun allowApp(c: Context, pkg: String, pin: String?): String {
            if (Guard.listAddsNothingNow(c, pkg)) return Guard.listAdd(c, pkg)
            val hours = Guard.ruleHours(c, pkg)
            if (hours >= Guard.NEVER) return "No. Your own rule says ${Guard.label(c, pkg)} never unblocks."
            val wait = if (hours > 0) maxOf(hours * HOUR, delayMinutes(c) * MINUTE) else null
            gate(c, "allowlist", pkg, pin, wait)?.let { return it }
            return Guard.listAdd(c, pkg)
        }

        /** Rules made before a rule could choose: they stay on during a pause, the stricter reading. Once. */
        fun keepOldRules(c: Context) {
            val p = Guard.prefs(c)
            if (p.getBoolean("keep_fix", false)) return
            if (!child(c)) {
                for (k in Guard.customRules(c).keys) Core.run(c, "set", "keep:$k on", false)
            }
            p.edit().putBoolean("keep_fix", true).commit()
        }

        /** One of the person's own rules, like ("app:snapchat", "7d") or ("site:example.com", "never"). Kept in
         *  the shared rules, so paired devices follow it too. A new or longer rule applies now; removing or
         *  shortening one waits as long as the rule itself, or needs the parent PIN on a child's phone.
         *  [keep]: the rule stays on during a pause, and only its own unblock (its own wait) lifts it. Without it, a
         *  pause lifts the rule along with everything else. */
        fun rule(c: Context, name: String, wait: String, pin: String?, keep: Boolean = false): String {
            val parentOk = child(c) && pinOk(c, pin)
            if (child(c) && !parentOk && ruleLoosens(c, name, wait)) return "That needs the parent PIN."
            val reply = forPhone(Core.run(c, "set", "rule:${name.trim()} ${wait.trim()}", parentOk)).let { if (child(c)) blocked(it) else it }
            // Keeping a rule through pauses is stricter, so it applies at once.
            if (keep && wait.trim() != "off" && !child(c)) Core.run(c, "set", "keep:${name.trim()} on", parentOk)
            Guard.apply(c)
            // Without device owner Paladin can't hide apps or hand browsers their blocked sites.
            return if (Guard.owner(c) || !name.trim().startsWith("app:")) reply else "$reply On this phone's setup, app rules follow your other devices but can't block apps here."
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

        fun approve(c: Context, pkg: String, key: String, list: Boolean = false): String {
            val h = MessageDigest.getInstance("SHA-256").digest(key.toByteArray()).joinToString("") { "%02x".format(it) }
            if (h != APPROVE_HASH) return "Wrong key."
            if (Guard.browser(c, pkg)) return "A browser waits the time lock."
            // An allow for an app that isn't there yet gets tidied away before it's installed.
            if (!Guard.installed(c, pkg)) return "Install ${Guard.label(c, pkg)} first, then it can be approved."
            if (Guard.ruleHours(c, pkg) > 0) return "Your own rule covers ${Guard.label(c, pkg)}, so it waits."
            val all = requests(c)
            for (i in 0 until all.length()) {
                val r = all.getJSONObject(i)
                if (r.optString("kind", "app") in setOf("app", "allowlist") && r.optString("arg", r.optString("pkg")) == pkg) cancelLocal(c, r.getInt("id"))
            }
            return if (list) Guard.listAdd(c, pkg) else Guard.allow(c, pkg)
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
                if (r.optString("kind", "app") in setOf("app", "allowlist")) heldByRule(c, r, arg)?.let { return it }
                cancelLocal(c, n)
                return when (r.optString("kind", "app")) {
                    "app" -> Guard.allow(c, arg)
                    "allowlist" -> Guard.listAdd(c, arg)
                    "setting" -> {
                        applySetting(c, arg)
                        Guard.apply(c)
                        "Done."
                    }
                    "remove" -> {
                        if (!parent(c) && !Core.view(c).optBoolean("paused", false)) return "Pause Paladin first. Once it's paused, you can remove it."
                        if (Guard.owner(c)) Guard.remove(c) else Standard.release(c)
                        "Paladin stopped protecting this phone. You can uninstall it now."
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

        /** From the background: every wait that ran out applies on its own, pausing included, and says so in a
         *  notification. Only Remove waits for a tap. */
        fun tick(c: Context) {
            noPasses(c)
            val all = requests(c)
            var changed = false
            for (i in 0 until all.length()) {
                val r = all.getJSONObject(i)
                val kind = r.optString("kind", "app")
                if (kind == "remove") {
                    // A ready Remove doesn't sit around for a bad night.
                    if (r.getLong("ready") + DAY < now()) cancelLocal(c, r.getInt("id"))
                    continue
                }
                if (r.getLong("ready") > now()) continue
                val id = r.getInt("id")
                go(c, id.toString())
                // One a rule holds back stays, and is tried again without a notice each time.
                val left = requests(c)
                if ((0 until left.length()).any { left.getJSONObject(it).getInt("id") == id }) continue
                val arg = r.optString("arg", r.optString("pkg"))
                notice(c, when (kind) {
                    "app", "allowlist" -> c.getString(R.string.auto_allowed, Guard.label(c, arg))
                    "pair" -> c.getString(R.string.auto_pair)
                    else -> settingDone(c, arg)
                })
                changed = true
            }
            changed = sharedTick(c) || changed
            val on = protectionOn(c)
            val p = Guard.prefs(c)
            if (Core.changed() || on != p.getBoolean("last_on", true)) changed = true
            p.edit().putBoolean("last_on", on).apply()
            if (changed) Guard.apply(c)
        }

        /** The shared rules' own waits: a pause that's ready starts, and changes that apply by themselves are
         *  announced once their time comes. True when something changed. */
        private fun sharedTick(c: Context): Boolean {
            val view = Core.view(c)
            val list = view.optJSONArray("requests") ?: JSONArray()
            val p = Guard.prefs(c)
            var changed = false
            val waiting = JSONObject()
            for (i in 0 until list.length()) {
                val r = list.getJSONObject(i)
                val ready = r.optLong("ready")
                if (!r.optBoolean("auto") && ready <= now()) {
                    Core.run(c, "go", r.getString("id"))
                    if (Core.view(c).optBoolean("paused", false)) notice(c, c.getString(R.string.auto_paused))
                    changed = true
                } else if (r.optBoolean("auto")) {
                    waiting.put(r.getString("id"), JSONObject().put("ready", ready).put("what", r.optString("what")))
                }
            }
            val before = try { JSONObject(p.getString("watching", "{}") ?: "{}") } catch (e: org.json.JSONException) { JSONObject() }
            for (id in before.keys()) {
                // Older versions saved the time alone, without what it was.
                val was = before.optJSONObject(id)
                val ready = was?.optLong("ready") ?: before.optLong(id)
                if (!waiting.has(id) && ready <= now()) {
                    notice(c, doneText(c, was?.optString("what").orEmpty()))
                    changed = true
                }
            }
            p.edit().putString("watching", waiting.toString()).apply()
            return changed
        }

        private fun notice(c: Context, text: String) {
            val nm = c.getSystemService(android.app.NotificationManager::class.java) ?: return
            nm.createNotificationChannel(android.app.NotificationChannel("updates", c.getString(R.string.updates_channel), android.app.NotificationManager.IMPORTANCE_DEFAULT))
            val n = android.app.Notification.Builder(c, "updates")
                .setSmallIcon(android.R.drawable.ic_lock_lock)
                .setContentTitle("Paladin")
                .setContentText(text)
                .setStyle(android.app.Notification.BigTextStyle().bigText(text))
                .setContentIntent(Guard.openApp(c))
                .setAutoCancel(true)
                .build()
            val id = Guard.prefs(c).getInt("notice_id", 100)
            Guard.prefs(c).edit().putInt("notice_id", if (id >= 199) 100 else id + 1).apply()
            try {
                nm.notify(id, n)
            } catch (e: SecurityException) {
            }
        }

        /** The apps hidden here. "ruled" marks the ones one of the person's app rules covers, which the app shows
         *  as that rule rather than twice. */
        private fun blockedApps(c: Context): List<Map<String, Any>> {
            val rules = Guard.customRules(c)
            return Guard.set(c, "blocked").sorted().map {
                mapOf("pkg" to it, "label" to Guard.label(c, it), "ruled" to (Guard.ruleHours(c, it, rules) > 0), "browser" to Guard.browser(c, it), "vpn" to Guard.vpn(c, it))
            }
        }

        /** An app rule picked from the list holds the package name; people see the app's name instead. A typed
         *  name ("Ana Vodafone") is kept as typed, since the rule itself has no spaces. */
        private fun ruleLabel(c: Context, kind: String, name: String, label: (String) -> String): String? = when {
            kind != "app" -> null
            name.contains('.') -> label(name)
            else -> Guard.prefs(c).getString("rule_label:app:$name", null)
        }

        /** The name the person typed for an app rule, kept to show the rule as they wrote it. */
        fun saveRuleLabel(c: Context, rule: String, label: String) {
            val text = label.trim()
            if (rule.startsWith("app:") && !rule.contains('.') && text.isNotEmpty()) Guard.prefs(c).edit().putString("rule_label:${rule.trim()}", text).apply()
        }

        /** An app rule's name as people read it: the app's name, or what they typed. */
        private fun ruleTitle(c: Context, name: String): String =
            if (name.contains('.')) Guard.label(c, name) else Guard.prefs(c).getString("rule_label:app:$name", null) ?: name

        /** What a change that applied by itself did, in a line people can read. */
        fun doneText(c: Context, what: String): String {
            // The shared rules capitalise an app rule's name; a package name starts lowercase again.
            fun name(t: String) = if (t.startsWith("app:")) ruleTitle(c, t.removePrefix("app:").replaceFirstChar { it.lowercase() }) else t.substringAfter(':')
            val (done, target) = readDone(what)
            return when (done) {
                "unprotected" -> c.getString(R.string.done_unprotected, Guard.label(c, target!!))
                "allowed" -> c.getString(R.string.auto_allowed, Guard.label(c, target!!))
                "rule_gone" -> c.getString(R.string.done_rule_gone, name(target!!))
                "rule_shorter" -> c.getString(R.string.done_rule_shorter, name(target!!))
                "rule_pause" -> c.getString(R.string.done_rule_pause, name(target!!))
                "filter_off" -> c.getString(R.string.done_filter_off)
                "installs_off" -> c.getString(R.string.done_installs_off)
                "lock_shorter" -> c.getString(R.string.done_lock_shorter)
                "unknown" -> c.getString(R.string.auto_applied)
                else -> c.getString(R.string.done_other, what)
            }
        }

        /** The same for one of this phone's own settings, from its request ("unprotect=net.quetta.browser"). */
        private fun settingDone(c: Context, arg: String): String {
            val (key, value) = arg.split("=", limit = 2).let { it[0] to it.getOrElse(1) { "" } }
            return when (key) {
                "blockInstalls" -> c.getString(R.string.done_installs_off)
                "unprotect" -> c.getString(R.string.done_unprotected, Guard.label(c, value))
                "dnsHost" -> c.getString(R.string.done_dns, value)
                else -> c.getString(R.string.done_other, arg)
            }
        }

        private fun device(d: JSONObject): Map<String, Any?> = mapOf(
            "id" to d.optString("id"),
            "name" to d.optString("name"),
            "label" to (if (d.isNull("label")) null else d.optString("label")),
            "role" to (if (d.isNull("role")) null else d.optString("role")),
            "ago" to (if (d.isNull("ago")) null else d.optInt("ago")),
        )

        /** The children's phones managed from here, each with its rules as the copy here has them. */
        private fun children(c: Context): List<Map<String, Any?>> = Core.kids(c).mapNotNull { group ->
            val v = try {
                JSONObject(Core.forKid(c, group, "view"))
            } catch (e: Exception) {
                return@mapNotNull null
            }
            val list = v.optJSONArray("devices")?.let { a -> (0 until a.length()).map { a.getJSONObject(it) } } ?: emptyList()
            val phone = list.firstOrNull { it.optString("role") == "child" } ?: list.firstOrNull() ?: return@mapNotNull null
            val s = v.optJSONObject("settings") ?: JSONObject()
            val rules = s.optJSONObject("rules") ?: JSONObject()
            device(phone) + mapOf(
                "group" to group,
                "paused" to v.optBoolean("paused", false),
                "siteFilter" to s.optBoolean("site_filter", true),
                "rules" to rules.keys().asSequence().filter { !it.startsWith("word:") }.sorted().map { k ->
                    val (kind, name) = k.split(":", limit = 2).let { it[0] to it.getOrElse(1) { "" } }
                    mapOf("kind" to kind, "name" to name, "hours" to rules.optLong(k))
                }.toList(),
            )
        }

        private fun describe(c: Context, r: JSONObject): String {
            val arg = r.optString("arg", r.optString("pkg"))
            return when (r.optString("kind", "app")) {
                "app" -> "Unblock ${Guard.label(c, arg)}"
                "allowlist" -> "Add ${Guard.label(c, arg)} to your allowed list"
                "remove" -> "Remove Paladin"
                "pair" -> "Pair another phone of yours"
                "setting" -> {
                    val (key, value) = arg.split("=", limit = 2).let { it[0] to it.getOrElse(1) { "" } }
                    when (key) {
                        "blockInstalls" -> if (value == "false") "Stop blocking new apps" else "Block new apps"
                        "unprotect" -> "Stop protecting ${Guard.label(c, value)}"
                        "dnsHost" -> "Use $value as the DNS filter"
                        else -> arg
                    }
                }
                else -> arg
            }
        }

        /** What isn't working, checked now, in plain words. Empty means everything is really on. */
        fun problems(c: Context, v: org.json.JSONObject): List<String> {
            val out = mutableListOf<String>()
            if (parent(c)) return out
            if (!Guard.owner(c)) return Standard.problems(c, v)
            if (v.optBoolean("off", false)) return out
            val host = Dns.wanted(c)
            if (host != null && Dns.online(c) && !Dns.matches(c)) out += "Private DNS isn't on $host yet, so adult sites aren't filtered. Paladin keeps trying; if this stays, check the address in Rules."
            if (v.optBoolean("broken", false)) out += "Paladin's shared rules didn't open, so it uses its strictest settings until they do."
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
            val newer = if (Core.newerPeer(c)) listOf("Another phone runs a newer Paladin. Update this one so they keep syncing.") else emptyList()
            return mapOf(
                "problems" to problems(c, v) + newer,
                "owner" to Guard.owner(c),
                "tier" to if (Guard.owner(c)) "strong" else "standard",
                "standard" to Standard.state(c),
                // Standard only: the guard that keeps Settings from switching Paladin off is off in Android's settings.
                "shieldOff" to (!parent(c) && !Guard.owner(c) && !v.optBoolean("off", false) && !Standard.released(c) && !Shield.enabled(c)),
                "setupDone" to r.setupDone,
                "mode" to r.mode,
                "on" to !v.optBoolean("off", false),
                "paused" to v.optBoolean("paused", false),
                "passUntil" to v.optLong("passUntil", 0) * 1000,
                "paired" to v.optBoolean("paired", false),
                "peers" to v.optInt("peers", 0),
                // After unpairing, the old phones are still in the history; they're not paired any more.
                "devices" to if (!v.optBoolean("paired", false)) emptyList() else (v.optJSONArray("devices") ?: JSONArray()).let { arr -> (0 until arr.length()).map { device(arr.getJSONObject(it)) } },
                "children" to children(c),
                "pairOpen" to pairOpen(c),
                "tourAtStart" to tourAtStart(c),
                "rules" to mapOf(
                    "blockInstalls" to blockInstalls(c),
                    "dnsFilter" to s.optBoolean("site_filter", true),
                    "delayMinutes" to (if (s.has("delay_minutes")) s.optInt("delay_minutes", 24 * 60) else s.optInt("delay_hours", 24) * 60),
                    "dnsHost" to r.dnsHost,
                ),
                "protected" to protectedApps(c).map { mapOf("pkg" to it, "label" to Guard.label(c, it)) },
                "browser" to if (Guard.owner(c)) (Guard.browsers(c)["current"] as String?)?.let { mapOf("pkg" to it, "label" to Guard.label(c, it)) } else null,
                "allowList" to Guard.allowList(c).map { mapOf("pkg" to it, "label" to Guard.label(c, it), "installed" to Guard.installed(c, it)) },
                "customRules" to Guard.keptRules(c).keys.let { kept ->
                    Guard.customRules(c).toSortedMap().map { (k, h) ->
                        val (kind, name) = k.split(":", limit = 2).let { it[0] to it.getOrElse(1) { "" } }
                        mapOf("kind" to kind, "name" to name, "hours" to h, "kept" to (k in kept), "label" to ruleLabel(c, kind, name) { Guard.label(c, it) })
                    }
                },
                "blocked" to blockedApps(c),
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
