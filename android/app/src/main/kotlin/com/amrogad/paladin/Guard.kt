package com.amrogad.paladin

import android.app.admin.DevicePolicyManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import android.os.UserManager
import android.util.Log
import org.json.JSONObject
import java.security.MessageDigest

/** Applies the rules to the phone. It only works while Paladin is the device owner. */
object Guard {
    const val TAG = "Paladin"
    /** Browsers other than Quetta. Even when they were on the phone on day one, they stay hidden unless
     *  allowed through a request that waited. */
    private val OTHER_BROWSERS = setOf(
        "com.brave.browser", "com.microsoft.emmx", "org.mozilla.firefox", "org.mozilla.firefox_beta", "org.mozilla.fenix",
        "org.mozilla.focus", "com.opera.browser", "com.opera.mini.native", "com.opera.gx", "com.duckduckgo.mobile.android",
        "com.kiwibrowser.browser", "com.vivaldi.browser", "org.torproject.torbrowser", "com.UCMobile.intl", "com.uc.browser.en",
        "mark.via.gp", "com.yandex.browser", "com.cloudmosa.puffinFree", "org.chromium.chrome", "com.ecosia.android",
    )
    /** Reddit apps whose package names don't say "reddit": an app rule for "reddit" covers them too. */
    private val REDDIT_CLIENTS = listOf(
        "com.laurencedawson", "free.reddit.news", "ml.docilealligator", "org.quantumbadger",
        "me.ccrama", "com.onelouder.baconreader", "com.andrewshu.android", "com.rubenmayayo",
    )
    /** Words in nearly every package name: a rule only matches these as a whole name, never inside one. */
    private val TOO_COMMON = setOf("com", "org", "net", "app", "apps", "android", "google", "mobile", "lite", "free", "pro")
    /** A rule whose app or site never unblocks (the core's RULE_NEVER). */
    const val NEVER = 100_000L
    /** Never hidden, even when an update makes them look new: every in-app browser and sign-in needs them. */
    private val NEVER_HIDE = setOf(
        "com.google.android.webview", "com.android.webview", "com.google.android.trichromelibrary",
        "com.google.android.gms", "com.android.vending", "com.google.android.gsf",
        // A rule can't take away the phone's own basics: Settings, calls and messages.
        "com.android.settings", "com.android.phone", "com.android.systemui", "com.android.dialer",
        "com.google.android.dialer", "com.android.contacts", "com.google.android.contacts", "com.android.mms",
        "com.google.android.apps.messaging", "com.android.emergency",
    )
    private const val SWEEP = 15 * 60 * 1000L
    /** The Private DNS filters Paladin set before 0.5.0, so they can be let go. */
    private val OLD_DNS = setOf("family.dns.mullvad.net", "family.adguard-dns.com")
    const val BROWSER = "net.quetta.browser"
    const val TAILSCALE = "com.tailscale.ipn"
    /** Browsers that ship with phones. They're system apps, so the new-app check skips them; these stay hidden
     *  unless allowed by name, even when Play reinstalls or Settings re-enables them. */
    private val SYSTEM_BROWSERS = setOf(
        "com.android.chrome", "com.mi.globalbrowser", "com.android.browser", "com.sec.android.app.sbrowser",
        "com.heytap.browser", "com.huawei.browser", "com.hihonor.baidu.browser", "com.opera.browser",
    )
    /** Browsers whose address bar the site filter reads (Chrome and the browsers built on it). They're treated like any
     *  other app; other browsers stay hidden unless allowed through a request that waited. */
    private val FILTERED_BROWSERS = setOf(
        "com.android.chrome", "org.chromium.chrome", "com.brave.browser", "com.kiwibrowser.browser", "com.vivaldi.browser",
    )
    /** Browsers that older versions gave managed settings to. Paladin's own filter does that work now. */
    private val CONFIGURED_BROWSERS = listOf(BROWSER, "com.microsoft.emmx")

    @Volatile private var watching = false
    fun watchStarted() { watching = true }
    fun watchStopped() { watching = false }
    fun watchRunning() = watching

    fun admin(c: Context) = ComponentName(c, Admin::class.java)
    fun dpm(c: Context): DevicePolicyManager = c.getSystemService(DevicePolicyManager::class.java)
    fun prefs(c: Context): SharedPreferences = c.getSharedPreferences("guard", Context.MODE_PRIVATE)
    fun owner(c: Context) = dpm(c).isDeviceOwnerApp(c.packageName)

    fun set(c: Context, key: String): MutableSet<String> = HashSet(prefs(c).getStringSet(key, emptySet()) ?: emptySet())

    @Synchronized
    fun setup(c: Context) {
        Rules.moveChildSettings(c)
        Rules.keepOldRules(c)
        if (!owner(c)) {
            Standard.apply(c)
            Tick.schedule(c)
            // The guard keeps Wi-Fi sync listening and points the site filter at each new browser.
            // A parent's phone blocks nothing, so it doesn't keep a guard running.
            val r = Rules.load(c)
            if (r.setupDone && r.mode != "parent" && !Standard.released(c)) {
                try {
                    c.startForegroundService(Intent(c, Watch::class.java))
                } catch (e: RuntimeException) {
                    Log.w(TAG, "starting the guard", e)
                }
            }
            return
        }
        if (!prefs(c).getBoolean("baseline", false)) {
            val all = set(c, "allowed")
            c.packageManager.getInstalledPackages(0).forEach { all.add(it.packageName) }
            prefs(c).edit().putStringSet("allowed", all).putBoolean("baseline", true)
                .putLong("owner_at", System.currentTimeMillis()).putBoolean("pass_fix", true).putBoolean("week_fix", true).commit()
        }
        // Made owner again after a removal: the site filter comes back too.
        if (prefs(c).getBoolean("released", false)) prefs(c).edit().remove("released").commit()
        pruneAllowed(c)
        val d = dpm(c)
        d.setShortSupportMessage(admin(c), c.getString(R.string.short_support))
        if (!prefs(c).getBoolean("browser_config_gone", false)) {
            CONFIGURED_BROWSERS.forEach { d.setApplicationRestrictions(admin(c), it, Bundle()) }
            prefs(c).edit().putBoolean("browser_config_gone", true).commit()
        }
        releaseDns(c)
        // The time lock counts on the clock, so the date and time can't be changed by hand.
        d.addUserRestriction(admin(c), UserManager.DISALLOW_CONFIG_DATE_TIME)
        // A factory reset would remove Paladin without the 24-hour wait that removing it takes.
        d.addUserRestriction(admin(c), UserManager.DISALLOW_FACTORY_RESET)
        // Safe mode starts the phone without Paladin; another user, a private space or a clone of an app
        // would be a phone inside the phone with none of these rules.
        for (r in strongRestrictions(c)) d.addUserRestriction(admin(c), r)
        d.setAutoTimeEnabled(admin(c), true)
        // Paladin's own notifications need this on Android 13 and later.
        if (Build.VERSION.SDK_INT >= 33) {
            d.setPermissionGrantState(admin(c), c.packageName, android.Manifest.permission.POST_NOTIFICATIONS, DevicePolicyManager.PERMISSION_GRANT_STATE_GRANTED)
        }
        Core.ensureOpen(c)
        // Phones set up before the tour showed got a 1-hour pass by default; the agreed length is 2 hours.
        if (!prefs(c).getBoolean("pass_fix", false)) {
            if (Core.view(c).getJSONObject("settings").optInt("pass_minutes") == 60) Core.run(c, "set", "pass-minutes 120", parentOk = true)
            prefs(c).edit().putBoolean("pass_fix", true).commit()
        }
        // Their week also started Monday 00:00; the agreed reset is Saturday 08:00.
        if (!prefs(c).getBoolean("week_fix", false)) {
            val s = Core.view(c).getJSONObject("settings")
            if (s.optInt("week_day", 1) == 1 && s.optInt("week_hour", 0) == 0) Core.run(c, "set", "week-start 152", parentOk = true)
            prefs(c).edit().putBoolean("week_fix", true).commit()
        }
        apply(c)
        c.startForegroundService(Intent(c, Watch::class.java))
        Tick.schedule(c)
    }

    /** Before 0.5.0 the site filter was Private DNS, locked, with VPN setup locked too and Tailscale kept off
     *  DNS. Paladin now reads browser addresses itself, so all of that is let go, once. */
    private fun releaseDns(c: Context) {
        if (prefs(c).getBoolean("dns_released", false)) return
        val d = dpm(c)
        if (d.getGlobalPrivateDnsHost(admin(c)) in OLD_DNS) d.setGlobalPrivateDnsModeOpportunistic(admin(c))
        d.clearUserRestriction(admin(c), UserManager.DISALLOW_CONFIG_PRIVATE_DNS)
        d.clearUserRestriction(admin(c), UserManager.DISALLOW_CONFIG_VPN)
        d.setApplicationRestrictions(admin(c), TAILSCALE, Bundle())
        prefs(c).edit().putBoolean("dns_released", true).commit()
    }

    /** The Strong-tier restrictions beyond the clock and factory reset. */
    private fun strongRestrictions(c: Context): List<String> {
        val list = mutableListOf(
            UserManager.DISALLOW_SAFE_BOOT,
            UserManager.DISALLOW_ADD_USER,
            UserManager.DISALLOW_ADD_MANAGED_PROFILE,
            UserManager.DISALLOW_USER_SWITCH,
        )
        if (Build.VERSION.SDK_INT >= 34) list += "no_add_clone_profile"
        if (Build.VERSION.SDK_INT >= 35) list += UserManager.DISALLOW_ADD_PRIVATE_PROFILE
        return list
    }

    fun installed(c: Context, pkg: String) = try {
        c.packageManager.getApplicationInfo(pkg, PackageManager.MATCH_UNINSTALLED_PACKAGES)
        true
    } catch (e: PackageManager.NameNotFoundException) {
        false
    }

    /** Every 15 minutes, and when the app opens: everything is put back in line, a full sweep included. */
    @Synchronized
    fun sweep(c: Context) {
        if (!owner(c)) return
        prefs(c).edit().putLong("swept_at", System.currentTimeMillis()).apply()
        pruneAllowed(c)
        for (r in strongRestrictions(c)) dpm(c).addUserRestriction(admin(c), r)
        apply(c)
    }

    fun sweepDue(c: Context) = System.currentTimeMillis() - prefs(c).getLong("swept_at", 0) > SWEEP

    /** Puts the phone in line with the current rules: everything on, or everything off during a pass or pause. */
    @Synchronized
    fun apply(c: Context) {
        Shield.changed()
        if (!owner(c)) {
            Standard.apply(c)
            return
        }
        // Made owner over adb, Android tells Paladin it's an admin before it's the owner, so the owner setup
        // (the apps already on the phone, the factory reset lock) can be missed. It runs here instead.
        if (!prefs(c).getBoolean("baseline", false)) {
            setup(c)
            return
        }
        val on = Rules.protectionOn(c)
        val d = dpm(c)
        val protectedApps = if (on) Rules.protectedApps(c) else emptyList()
        d.setUserControlDisabledPackages(admin(c), protectedApps + c.packageName)
        val wasProtected = set(c, "uninstall_blocked")
        (wasProtected - protectedApps.toSet()).forEach { d.setUninstallBlocked(admin(c), it, false) }
        protectedApps.forEach { d.setUninstallBlocked(admin(c), it, true) }
        prefs(c).edit().putStringSet("uninstall_blocked", protectedApps.toSet()).commit()
        browsersWithoutFilter(c, on && Rules.siteFilterOn(c) && !Shield.enabled(c))
        ownDns(c, on)
        if (on) {
            val rules = customRules(c)
            forgetForNewRules(c, rules)
            restoreAfterRules(c, rules)
            allowedByParent(c, rules)
            if (!Rules.blockInstalls(c)) {
                // New apps aren't blocked, but apps one of the person's rules covers stay hidden.
                val blocked = set(c, "blocked")
                val free = blocked.filter { ruleHours(c, it, rules) == 0L }
                free.forEach { d.setApplicationHidden(admin(c), it, false) }
                prefs(c).edit().putStringSet("blocked", blocked - free.toSet()).commit()
            }
            scan(c, rules)
        } else {
            // A pass or pause lifts everything except the rules the person keeps in passes.
            val rules = customRules(c)
            val kept = keptRules(c, rules)
            val waited = set(c, "waited_ok")
            set(c, "blocked").forEach { if (ruleHours(c, it, kept) > 0 && it !in waited) hide(c, it) else d.setApplicationHidden(admin(c), it, false) }
            if (kept.keys.any { it.startsWith("app:") }) {
                c.packageManager.getInstalledPackages(0).map { it.packageName }.filter { ruleHours(c, it, kept) > 0 }.forEach { check(c, it, rules) }
            }
        }
    }

    /** The person's own rules that stay in force during passes, with their hours. The last ones read are kept,
     *  so a core that doesn't answer never drops one. */
    fun keptRules(c: Context, rules: Map<String, Long> = customRules(c)): Map<String, Long> {
        val p = prefs(c)
        val v = Core.view(c)
        val text = if (v.optBoolean("broken", false)) {
            p.getString("keep_cache", "[]") ?: "[]"
        } else {
            (v.optJSONObject("settings")?.optJSONArray("keep") ?: org.json.JSONArray()).toString().also {
                if (it != p.getString("keep_cache", null)) p.edit().putString("keep_cache", it).apply()
            }
        }
        val a = org.json.JSONArray(text)
        val names = (0 until a.length()).map { a.getString(it) }.toSet()
        return rules.filterKeys { it in names }
    }

    /** The person's own rules from the shared rules, as "app:snapchat" or "site:example.com" to hours. The
     *  last ones read are kept, so a core that doesn't answer never drops a rule. */
    fun customRules(c: Context): Map<String, Long> {
        val p = prefs(c)
        val v = Core.view(c)
        val text = if (v.optBoolean("broken", false)) {
            p.getString("rules_cache", "{}") ?: "{}"
        } else {
            (v.optJSONObject("settings")?.optJSONObject("rules") ?: JSONObject()).toString().also {
                if (it != p.getString("rules_cache", null)) p.edit().putString("rules_cache", it).apply()
            }
        }
        val o = JSONObject(text)
        return o.keys().asSequence().associateWith { o.optLong(it) }
    }

    /** The longest wait, in hours, among the app rules that cover this app (0: none). The package name or the
     *  app's name on screen counts; a word inside a package name counts only for apps the person installed,
     *  so a rule can never hide a part of the phone by accident. */
    fun ruleHours(c: Context, pkg: String, rules: Map<String, Long> = customRules(c)): Long {
        if (pkg == c.packageName || pkg in NEVER_HIDE) return 0
        val apps = rules.filterKeys { it.startsWith("app:") }
        if (apps.isEmpty()) return 0
        val pm = c.packageManager
        val ai = try {
            pm.getApplicationInfo(pkg, PackageManager.MATCH_UNINSTALLED_PACKAGES)
        } catch (e: PackageManager.NameNotFoundException) {
            null
        }
        val system = ai != null && ai.flags and ApplicationInfo.FLAG_SYSTEM != 0
        // Rule names have no spaces, so "Microsoft Teams" is matched as "microsoftteams".
        val name by lazy { ai?.let { pm.getApplicationLabel(it).toString().lowercase().replace(" ", "") } ?: "" }
        return apps.filterKeys { key ->
            val w = key.removePrefix("app:")
            val word = w.length >= 4 && w !in TOO_COMMON
            pkg == w || (!system && word && (pkg.contains(w) || (w == "reddit" && REDDIT_CLIENTS.any { pkg.startsWith(it) }))) || name == w
        }.values.maxOrNull() ?: 0
    }

    /** A new or longer app rule covers apps already allowed too: they're hidden until a request waits the rule. */
    private fun forgetForNewRules(c: Context, rules: Map<String, Long>) {
        val seen = set(c, "rules_seen").mapNotNull { e -> e.split('=', limit = 2).takeIf { it.size == 2 }?.let { it[0] to (it[1].toLongOrNull() ?: 0) } }.toMap()
        val stricter = rules.filter { (k, h) -> k.startsWith("app:") && h > (seen[k] ?: 0) }
        if (stricter.isNotEmpty()) {
            val allowed = set(c, "allowed")
            val waited = set(c, "waited_ok")
            val hit = (allowed + waited).filter { ruleHours(c, it, stricter) > 0 }.toSet()
            if (hit.isNotEmpty()) {
                val taken = set(c, "rule_taken") + allowed.filter { it in hit }.map { "allowed:$it" } + waited.filter { it in hit }.map { "waited_ok:$it" }
                prefs(c).edit().putStringSet("allowed", allowed - hit).putStringSet("waited_ok", waited - hit).putStringSet("rule_taken", taken).commit()
                Log.i(TAG, "a rule covers apps that were allowed: $hit")
            }
        }
        prefs(c).edit().putStringSet("rules_seen", rules.map { (k, h) -> "$k=$h" }.toSet()).commit()
    }

    /** Removing a rule undoes only what it did: apps it took off the allowed list come back, and apps it hid
     *  that nothing else hides (a system app, a trusted one) show again. */
    private fun restoreAfterRules(c: Context, rules: Map<String, Long>) {
        val taken = set(c, "rule_taken")
        val back = taken.filter { ruleHours(c, it.substringAfter(':'), rules) == 0L }.toSet()
        val allowed = set(c, "allowed").apply { addAll(back.filter { it.startsWith("allowed:") }.map { it.substringAfter(':') }) }
        val waited = set(c, "waited_ok").apply { addAll(back.filter { it.startsWith("waited_ok:") }.map { it.substringAfter(':') }) }
        if (back.isNotEmpty()) {
            prefs(c).edit().putStringSet("allowed", allowed).putStringSet("waited_ok", waited).putStringSet("rule_taken", taken - back).commit()
        }
        val blocked = set(c, "blocked")
        val free = blocked.filter { pkg ->
            if (ruleHours(c, pkg, rules) > 0) return@filter false
            if (allowed(c, pkg, rules)) return@filter true
            val ai = try {
                c.packageManager.getApplicationInfo(pkg, PackageManager.MATCH_UNINSTALLED_PACKAGES)
            } catch (e: PackageManager.NameNotFoundException) {
                null
            }
            ai != null && ai.flags and ApplicationInfo.FLAG_SYSTEM != 0 && !browser(pkg)
        }.toSet()
        if (free.isEmpty()) return
        free.forEach { dpm(c).setApplicationHidden(admin(c), it, false) }
        prefs(c).edit().putStringSet("blocked", blocked - free).commit()
        Log.i(TAG, "a rule was removed, apps back: $free")
    }

    /** The site filter is Paladin's accessibility service. While it's switched off, browsers stay hidden, so
     *  switching it off never opens the web; they come back as soon as it's on again. */
    private fun browsersWithoutFilter(c: Context, hideThem: Boolean) {
        val d = dpm(c)
        val hidden = set(c, "filter_hidden")
        if (hideThem) {
            val browsers = Shield.browsers(c) - NEVER_HIDE
            if (browsers.isEmpty()) return
            browsers.forEach { d.setApplicationHidden(admin(c), it, true) }
            prefs(c).edit().putStringSet("filter_hidden", hidden + browsers).commit()
            Log.i(TAG, "site filter off, browsers hidden: $browsers")
        } else if (hidden.isNotEmpty()) {
            val blocked = set(c, "blocked")
            hidden.filter { it !in blocked }.forEach { d.setApplicationHidden(admin(c), it, false) }
            prefs(c).edit().putStringSet("filter_hidden", emptySet()).commit()
        }
    }

    fun browser(pkg: String) = (pkg in OTHER_BROWSERS || pkg in SYSTEM_BROWSERS) && pkg !in FILTERED_BROWSERS

    fun allowed(c: Context, pkg: String, rules: Map<String, Long> = customRules(c)): Boolean {
        if (pkg == c.packageName || pkg in NEVER_HIDE) return true
        // Allowed only through a request that waited, never by having been on the phone on day one.
        if (browser(pkg) && pkg !in set(c, "waited_ok")) return false
        if (ruleHours(c, pkg, rules) > 0 && pkg !in set(c, "waited_ok")) return false
        if (trustedSigner(c, pkg)) return true
        return set(c, "allowed").contains(pkg)
    }

    private fun signer(c: Context, pkg: String): String? = try {
        val info = c.packageManager.getPackageInfo(pkg, PackageManager.GET_SIGNING_CERTIFICATES or PackageManager.MATCH_UNINSTALLED_PACKAGES)
        info.signingInfo?.apkContentsSigners?.firstOrNull()?.toByteArray()?.let { bytes ->
            MessageDigest.getInstance("SHA-256").digest(bytes).joinToString("") { "%02x".format(it) }
        }
    } catch (e: PackageManager.NameNotFoundException) {
        null
    }

    /** Trusted apps, as "package=signing key": apps the person builds or reinstalls often.
     *  A reinstall passes at once only with the key pinned when it was trusted, so a fake with the same name
     *  waits like any new app. */
    private fun trusted(c: Context): Map<String, String> =
        set(c, "trusted").mapNotNull { e -> e.split('=', limit = 2).takeIf { it.size == 2 }?.let { it[0] to it[1] } }.toMap()

    private fun trustedSigner(c: Context, pkg: String): Boolean {
        val pinned = trusted(c)[pkg] ?: return false
        return signer(c, pkg) == pinned
    }

    fun trustedApps(c: Context): List<String> = trusted(c).keys.sorted()

    /** Trusts an app that is on the phone and allowed now, pinning its signing key. Instant: the app is already allowed. */
    @Synchronized
    fun trust(c: Context, pkg: String): String {
        if (!allowed(c, pkg) || pkg in set(c, "blocked")) return "${label(c, pkg)} is blocked, so it can't be trusted. Allow it first."
        val key = signer(c, pkg) ?: return "${label(c, pkg)} isn't on this phone."
        val entries = set(c, "trusted").filterNot { it.startsWith("$pkg=") }.toMutableSet().apply { add("$pkg=$key") }
        prefs(c).edit().putStringSet("trusted", entries).commit()
        return "${label(c, pkg)} is trusted: reinstalls signed with the same key pass at once."
    }

    @Synchronized
    fun untrust(c: Context, pkg: String): String {
        val entries = set(c, "trusted").filterNot { it.startsWith("$pkg=") }.toSet()
        prefs(c).edit().putStringSet("trusted", entries).commit()
        return "${label(c, pkg)} is no longer trusted."
    }

    /** Takes apps that are gone from the phone off the allowed list, so reinstalling one counts as a new app. */
    @Synchronized
    fun pruneAllowed(c: Context) {
        val pm = c.packageManager
        val present = pm.getInstalledPackages(0).map { it.packageName }.toSet()
        val allowed = set(c, "allowed")
        // Hidden apps aren't in `present`, so ask the package manager whether the app is there at all.
        val gone = allowed.filter {
            it !in present && try {
                pm.getApplicationInfo(it, PackageManager.MATCH_UNINSTALLED_PACKAGES)
                false
            } catch (e: PackageManager.NameNotFoundException) {
                true
            }
        }
        if (gone.isEmpty()) return
        allowed.removeAll(gone.toSet())
        prefs(c).edit().putStringSet("allowed", allowed).commit()
        Log.i(TAG, "no longer installed, taken off the allowed list: $gone")
    }

    /** Called when an app is removed for good: it leaves the allowed list. */
    @Synchronized
    fun forget(c: Context, pkg: String) {
        if (pkg == c.packageName) return
        val allowed = set(c, "allowed")
        if (allowed.remove(pkg)) prefs(c).edit().putStringSet("allowed", allowed).commit()
    }

    @Synchronized
    fun check(c: Context, pkg: String, rules: Map<String, Long> = customRules(c), block: Boolean = Rules.blockInstalls(c)) {
        if (!owner(c) || allowed(c, pkg, rules)) return
        // During a pass only the rules kept in passes still hide apps.
        if (!Rules.protectionOn(c) && ruleHours(c, pkg, keptRules(c, rules)) == 0L) return
        val ruled = ruleHours(c, pkg, rules) > 0
        if (!ruled && !block) return
        val ai = try {
            c.packageManager.getApplicationInfo(pkg, PackageManager.MATCH_UNINSTALLED_PACKAGES)
        } catch (e: PackageManager.NameNotFoundException) {
            return
        }
        if (ai.flags and ApplicationInfo.FLAG_SYSTEM != 0 && !browser(pkg) && !ruled) return
        hide(c, pkg)
        val blocked = set(c, "blocked").apply { add(pkg) }
        prefs(c).edit().putStringSet("blocked", blocked).commit()
        Log.i(TAG, "blocked $pkg")
    }

    /** Android 16 keeps a hide in its policy store after the app is uninstalled, so a reinstall comes back
     *  visible and asking to hide it again changes nothing. Showing it first makes the hide land. */
    private fun hide(c: Context, pkg: String) {
        val d = dpm(c)
        d.setApplicationHidden(admin(c), pkg, true)
        if (visible(c, pkg)) {
            d.setApplicationHidden(admin(c), pkg, false)
            d.setApplicationHidden(admin(c), pkg, true)
            Log.i(TAG, "hide was stale, set again: $pkg hidden=${!visible(c, pkg)}")
        }
    }

    private fun visible(c: Context, pkg: String) = try {
        c.packageManager.getApplicationInfo(pkg, PackageManager.MATCH_DISABLED_COMPONENTS)
        true
    } catch (e: PackageManager.NameNotFoundException) {
        false
    }

    fun scan(c: Context, rules: Map<String, Long> = customRules(c)) {
        val block = Rules.blockInstalls(c)
        c.packageManager.getInstalledPackages(0).forEach { check(c, it.packageName, rules, block) }
        SYSTEM_BROWSERS.forEach { check(c, it, rules, block) }
        OTHER_BROWSERS.forEach { check(c, it, rules, block) }
        set(c, "blocked").forEach { if (visible(c, it)) hide(c, it) }
    }

    /** On a child's phone, apps a parent allowed from their phone. One of the rules still wins over an allow. */
    private fun allowedByParent(c: Context, rules: Map<String, Long>) {
        val allowed = set(c, "allowed")
        for (pkg in Rules.parentAllowed(c)) {
            if (pkg !in allowed && ruleHours(c, pkg, rules) == 0L && installed(c, pkg)) allow(c, pkg)
        }
    }

    /** Takes an app back off the allowed list, so it's hidden again like any new app. */
    @Synchronized
    fun disallow(c: Context, pkg: String): String {
        prefs(c).edit().putStringSet("allowed", set(c, "allowed").apply { remove(pkg) }).commit()
        check(c, pkg)
        return "${label(c, pkg)} is blocked again."
    }

    /** Allows an app. Only reached after a request waited (or a parent's PIN, or adb). */
    @Synchronized
    fun allow(c: Context, pkg: String): String {
        val allowed = set(c, "allowed").apply { add(pkg) }
        val blocked = set(c, "blocked").apply { remove(pkg) }
        val waited = set(c, "waited_ok").apply { if (browser(pkg) || ruleHours(c, pkg) > 0) add(pkg) }
        prefs(c).edit().putStringSet("allowed", allowed).putStringSet("blocked", blocked).putStringSet("waited_ok", waited).commit()
        if (owner(c)) dpm(c).setApplicationHidden(admin(c), pkg, false)
        return "${label(c, pkg)} is allowed."
    }

    /** A Private DNS filter set over adb for the owner's own phone; the app doesn't offer it. It follows protection
     *  (off in a pause, back on resume) and has no command to take it off. */
    fun setOwnDns(c: Context, host: String): String {
        if (!owner(c)) return "Needs Paladin as the device owner."
        if (!Regex("^[a-z0-9-]+(\\.[a-z0-9-]+)+$").matches(host)) return "Not a host name: $host"
        prefs(c).edit().putString("own_dns", host).commit()
        apply(c)
        return "Private DNS set to $host and locked."
    }

    private fun ownDns(c: Context, on: Boolean) {
        val host = prefs(c).getString("own_dns", null) ?: return
        val d = dpm(c)
        if (on) {
            d.addUserRestriction(admin(c), UserManager.DISALLOW_CONFIG_PRIVATE_DNS)
            // Android checks the host before taking it, which can take a while.
            if (d.getGlobalPrivateDnsHost(admin(c)) != host) Thread { d.setGlobalPrivateDnsModeSpecifiedHost(admin(c), host) }.start()
        } else {
            d.clearUserRestriction(admin(c), UserManager.DISALLOW_CONFIG_PRIVATE_DNS)
            if (d.getGlobalPrivateDnsHost(admin(c)) == host) d.setGlobalPrivateDnsModeOpportunistic(admin(c))
        }
        if (prefs(c).getBoolean("own_dns_apps", false) == on) return
        // The browsers' own secure DNS, proxies and extensions would each go around the DNS filter, and
        // Tailscale may not take over DNS or route through an exit node.
        for ((pkg, config) in dnsLockdown()) d.setApplicationRestrictions(admin(c), pkg, if (on) config else Bundle())
        prefs(c).edit().putBoolean("own_dns_apps", on).commit()
    }

    /** enhanced-h264ify, SponsorBlock and uBlock Origin, the extensions kept in browsers that have them. */
    private val KEPT_EXTENSIONS = listOf("omkfmpieigblcllmkgbflkikinpkodlk", "mnjggcdmjocbbbhaepdhchncahnbgone", "cjpalhdlnbpafiamejdnhcphjbkeiagm")

    private fun dnsLockdown(): Map<String, Bundle> {
        val browser = Bundle().apply {
            putString("DnsOverHttpsMode", "off")
            putString("ProxyMode", "direct")
            putString("ExtensionInstallBlocklist", """["*"]""")
            putString("ExtensionInstallAllowlist", KEPT_EXTENSIONS.joinToString(",", "[", "]") { "\"$it\"" })
        }
        val tailscale = Bundle().apply {
            putString("UseTailscaleDNSSettings", "never")
            putString("ExitNodesPicker", "hide")
        }
        return (FILTERED_BROWSERS + BROWSER).associateWith { browser } + (TAILSCALE to tailscale)
    }

    /** Takes every rule off and gives up device owner, so Paladin can be uninstalled like any app. */
    @Synchronized
    fun remove(c: Context) {
        if (!owner(c)) return
        val d = dpm(c)
        d.setUserControlDisabledPackages(admin(c), emptyList())
        set(c, "uninstall_blocked").forEach { d.setUninstallBlocked(admin(c), it, false) }
        (set(c, "blocked") + set(c, "filter_hidden")).forEach { d.setApplicationHidden(admin(c), it, false) }
        releaseDns(c)
        ownDns(c, false)
        prefs(c).edit().remove("own_dns").remove("own_dns_apps").commit()
        d.clearUserRestriction(admin(c), UserManager.DISALLOW_CONFIG_DATE_TIME)
        d.clearUserRestriction(admin(c), UserManager.DISALLOW_FACTORY_RESET)
        for (r in strongRestrictions(c)) d.clearUserRestriction(admin(c), r)
        Tick.cancel(c)
        CONFIGURED_BROWSERS.forEach { d.setApplicationRestrictions(admin(c), it, Bundle()) }
        c.stopService(Intent(c, Watch::class.java))
        // The site filter lets go too.
        prefs(c).edit().putBoolean("released", true).commit()
        d.clearDeviceOwnerApp(c.packageName)
    }

    /** The app's own name. It's saved each time it's read, so the name stays right after the app is uninstalled. */
    fun label(c: Context, pkg: String): String {
        val saved = "name:$pkg"
        return try {
            val pm = c.packageManager
            val name = pm.getApplicationLabel(pm.getApplicationInfo(pkg, PackageManager.MATCH_UNINSTALLED_PACKAGES)).toString()
            if (name.isNotBlank() && name != pkg) {
                if (prefs(c).getString(saved, null) != name) prefs(c).edit().putString(saved, name).apply()
                name
            } else {
                prefs(c).getString(saved, null) ?: AppNames.guess(pkg)
            }
        } catch (e: PackageManager.NameNotFoundException) {
            prefs(c).getString(saved, null) ?: AppNames.guess(pkg)
        }
    }

    /** Apps someone could pick to protect: everything with a launcher icon, except Paladin. */
    fun launchable(c: Context): List<Map<String, String>> {
        val pm = c.packageManager
        val intent = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
        return pm.queryIntentActivities(intent, 0)
            .map { it.activityInfo.packageName }
            .distinct()
            .filter { it != c.packageName }
            .map { mapOf("pkg" to it, "label" to label(c, it)) }
            .sortedBy { it["label"]!!.lowercase() }
    }

    fun statusText(c: Context): String =
        "owner=${owner(c)} shield=${Shield.enabled(c)} on=${Rules.protectionOn(c)} " +
            "allowed=${set(c, "allowed").size} blocked=${set(c, "blocked").sorted()}"
}
