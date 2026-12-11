package com.amrogad.paladin

import android.app.admin.DevicePolicyManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.SharedPreferences
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.net.Uri
import android.net.VpnService
import android.os.Build
import android.os.Bundle
import android.os.UserManager
import android.util.Log
import org.json.JSONArray
import org.json.JSONObject
import java.security.MessageDigest

/** Applies the rules to the phone. It only works while Paladin is the device owner. */
object Guard {
    const val TAG = "Paladin"
    /** Browsers Paladin can't give its settings to. With the adult filter on, they stay hidden unless allowed
     *  through a request that waited, even when they were on the phone on day one: their own secure DNS, proxy or
     *  VPN would go around the filter. Edge takes the settings, but its built-in VPN has none to switch it off. */
    private val OTHER_BROWSERS = setOf(
        "com.microsoft.emmx", "com.microsoft.emmx.beta", "com.microsoft.emmx.dev", "com.microsoft.emmx.canary", "org.mozilla.firefox", "org.mozilla.firefox_beta", "org.mozilla.fenix", "org.mozilla.focus", "org.mozilla.klar",
        "org.mozilla.fennec_fdroid", "us.spotco.fennec_dos", "org.ironfoxoss.ironfox", "com.opera.browser", "com.opera.browser.beta",
        "com.opera.mini.native", "com.opera.gx", "com.duckduckgo.mobile.android", "org.torproject.torbrowser", "com.UCMobile.intl",
        "com.uc.browser.en", "mark.via.gp", "com.yandex.browser", "com.cloudmosa.puffinFree", "com.ecosia.android",
        "com.aloha.browser", "com.ghostery.android.ghostery", "com.stoutner.privacybrowser.standard", "acr.browser.lightning",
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
    const val BROWSER = "net.quetta.browser"
    const val TAILSCALE = "com.tailscale.ipn"
    /** Browsers that ship with phones. They're system apps, so the new-app check skips them; these stay hidden
     *  unless allowed by name, even when Play reinstalls or Settings re-enables them. */
    private val SYSTEM_BROWSERS = setOf(
        "com.android.chrome", "com.mi.globalbrowser", "com.android.browser", "com.sec.android.app.sbrowser",
        "com.heytap.browser", "com.huawei.browser", "com.hihonor.baidu.browser", "com.opera.browser",
    )
    /** Browsers that take Paladin's settings through Android's managed configurations, checked in each one's app
     *  (2026-12-05): their own secure DNS, proxies, VPN and extensions off, Google SafeSearch on, the person's
     *  blocked sites. They're treated like any other app. */
    private val MANAGED_BROWSERS = setOf(
        BROWSER, "com.android.chrome", "com.chrome.beta", "com.chrome.dev", "com.chrome.canary", "org.chromium.chrome",
        "com.brave.browser", "com.brave.browser_beta", "com.brave.browser_nightly", "com.vivaldi.browser", "com.vivaldi.browser.snapshot",
        "com.kiwibrowser.browser", "org.cromite.cromite",
    )
    private val BRAVE = setOf("com.brave.browser", "com.brave.browser_beta", "com.brave.browser_nightly")
    /** Reddit's pages where adult content is switched on, blocked while the adult filter is on. */
    private val REDDIT_SETTINGS = listOf("reddit.com/settings", "reddit.com/prefs")
    /** Torrent sites with adult sections and torrent search engines, blocked while the adult filter is on. */
    private val TORRENT_SITES = listOf(
        "1337x.to", "1337x.st", "1337x.ws", "1337x.eu", "1337x.se", "1337x.is", "1337x.gd", "x1337x.ws", "x1337x.eu", "x1337x.se",
        "thepiratebay.org", "thepiratebay10.org", "thepiratebay0.org", "tpb.party", "piratebay.live", "pirateproxy.live",
        "torrentgalaxy.to", "torrentgalaxy.mx", "tgx.rs", "tgx.sb", "limetorrents.lol", "limetorrents.info",
        "kickasstorrents.to", "kickasstorrent.cr", "katcr.to", "kat.am", "rutracker.org", "rutracker.net", "rarbg.to",
        "rargb.to", "torlock.com", "zooqle.com", "glodls.to", "magnetdl.com", "torrentfunk.com", "yourbittorrent.com",
        "torrentkitty.tv", "skytorrents.lol", "extratorrent.st", "torrentdownloads.pro", "torrentdownload.info",
        "torrentproject2.com", "solidtorrents.to", "solidtorrents.eu", "bitsearch.to", "btdig.com", "btdigg.org",
        "torrentz2.nz", "torrentz2.eu", "idope.se", "btsow.com", "knaben.eu", "knaben.org", "snowfl.com", "bt4g.org",
        "bt4gprx.com", "btdb.eu", "isohunt.to", "demonoid.is", "sukebei.nyaa.si", "pornolab.net", "empornium.is",
        "nnmclub.to", "torrent9.fm", "iptorrents.com", "torrentday.com",
    )
    /** Browsers older versions gave settings to, so removing Paladin clears them too. */
    private val OLD_CONFIGURED = setOf("com.microsoft.emmx")
    /** enhanced-h264ify, SponsorBlock and uBlock Origin: the extensions kept in browsers that have them. */
    private val KEPT_EXTENSIONS = listOf("omkfmpieigblcllmkgbflkikinpkodlk", "mnjggcdmjocbbbhaepdhchncahnbgone", "cjpalhdlnbpafiamejdnhcphjbkeiagm")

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
            Tick.schedule(c)
            // The guard keeps Wi-Fi sync listening and checks the Private DNS filter.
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
        Rules.takeOwnDns(c)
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
        if (!owner(c)) return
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
        showFilterHidden(c)
        Dns.force(c)
        pushPolicies(c)
        if (on) {
            val rules = customRules(c)
            forgetForNewRules(c, rules)
            restoreAfterRules(c, rules)
            allowedByParent(c, rules)
            val bypass = filterBypass(c)
            if (!Rules.blockInstalls(c)) {
                // New apps aren't blocked, but apps one of the person's rules covers stay hidden, and so do browsers
                // and VPN apps that would go around the adult filter.
                val blocked = set(c, "blocked")
                val free = blocked.filter { ruleHours(c, it, rules) == 0L && it !in bypass }
                free.forEach { d.setApplicationHidden(admin(c), it, false) }
                prefs(c).edit().putStringSet("blocked", blocked - free.toSet()).commit()
            }
            scan(c, rules, bypass)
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
     *  last ones read are kept, so a core that doesn't answer never drops a rule. Word rules, from versions that
     *  read browser addresses, do nothing on a phone now, so they're left out. */
    fun customRules(c: Context): Map<String, Long> = allRules(c).filterKeys { !it.startsWith("word:") }

    private fun allRules(c: Context): Map<String, Long> {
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
     *  app's name on screen counts; a word inside either counts only for apps the person installed,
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
            pkg == w || (!system && word && (pkg.contains(w) || name.contains(w) || (w == "reddit" && REDDIT_CLIENTS.any { pkg.startsWith(it) }))) || name == w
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
        val filter = Rules.siteFilterOn(c)
        val free = blocked.filter { pkg ->
            if (ruleHours(c, pkg, rules) > 0) return@filter false
            val bypass = filter && bypassApp(c, pkg)
            if (allowed(c, pkg, rules, bypass)) return@filter true
            val ai = try {
                c.packageManager.getApplicationInfo(pkg, PackageManager.MATCH_UNINSTALLED_PACKAGES)
            } catch (e: PackageManager.NameNotFoundException) {
                null
            }
            ai != null && ai.flags and ApplicationInfo.FLAG_SYSTEM != 0 && !bypass
        }.toSet()
        if (free.isEmpty()) return
        free.forEach { dpm(c).setApplicationHidden(admin(c), it, false) }
        prefs(c).edit().putStringSet("blocked", blocked - free).commit()
        Log.i(TAG, "a rule was removed, apps back: $free")
    }

    /** Before 0.9 the address-bar filter hid every browser while it was switched off. It's gone, so they come
     *  back (unless something else hides them), once. */
    private fun showFilterHidden(c: Context) {
        val hidden = set(c, "filter_hidden")
        if (hidden.isEmpty()) return
        val blocked = set(c, "blocked")
        hidden.filter { it !in blocked }.forEach { dpm(c).setApplicationHidden(admin(c), it, false) }
        prefs(c).edit().putStringSet("filter_hidden", emptySet()).commit()
    }

    /** A browser Paladin knows and can't give its settings to. */
    fun knownBrowser(pkg: String) = (pkg in OTHER_BROWSERS || pkg in SYSTEM_BROWSERS) && pkg !in MANAGED_BROWSERS

    private const val QUERY = PackageManager.MATCH_ALL or PackageManager.MATCH_DISABLED_COMPONENTS or PackageManager.MATCH_UNINSTALLED_PACKAGES

    /** Apps the person installed that open any web address (browsers Paladin doesn't know) or run a VPN: [pkg]
     *  alone, or every app when it's null. System apps aren't counted, so a part of the phone is never hidden. */
    private fun found(c: Context, pkg: String?): Pair<Set<String>, Set<String>> {
        val pm = c.packageManager
        fun user(ai: ApplicationInfo) = ai.flags and ApplicationInfo.FLAG_SYSTEM == 0
        val web = Intent(Intent.ACTION_VIEW, Uri.parse("http://example.com/")).addCategory(Intent.CATEGORY_BROWSABLE)
        val vpn = Intent(VpnService.SERVICE_INTERFACE)
        if (pkg != null) {
            web.setPackage(pkg)
            vpn.setPackage(pkg)
        }
        val browsers = pm.queryIntentActivities(web, QUERY).map { it.activityInfo }.filter { user(it.applicationInfo) }.map { it.packageName }
        val vpns = pm.queryIntentServices(vpn, QUERY).map { it.serviceInfo }
            .filter { it.permission == android.Manifest.permission.BIND_VPN_SERVICE && user(it.applicationInfo) }.map { it.packageName }
        return browsers.toSet() to vpns.toSet()
    }

    /** A browser Paladin can't give its settings to: a known one, or an app the person installed that opens any
     *  web address. */
    fun browser(c: Context, pkg: String) = knownBrowser(pkg) || (pkg !in MANAGED_BROWSERS && pkg in found(c, pkg).first)

    /** An app the person installed that runs a VPN, which would take the phone's traffic around the DNS filter. */
    fun vpn(c: Context, pkg: String) = pkg in found(c, pkg).second

    /** Apps that would go around the adult filter: browsers Paladin can't give its settings to, and VPN apps. */
    fun bypassApps(c: Context): Set<String> {
        val (browsers, vpns) = found(c, null)
        return (OTHER_BROWSERS + SYSTEM_BROWSERS + browsers + vpns) - MANAGED_BROWSERS - NEVER_HIDE - c.packageName
    }

    fun bypassApp(c: Context, pkg: String): Boolean {
        if (pkg == c.packageName || pkg in NEVER_HIDE || pkg in MANAGED_BROWSERS) return false
        if (knownBrowser(pkg)) return true
        val (browsers, vpns) = found(c, pkg)
        return pkg in browsers || pkg in vpns
    }

    /** Installed for this person, hidden or not: an app a system image ships but that was removed for them doesn't
     *  count. */
    private fun onPhone(c: Context, pkg: String) = try {
        c.packageManager.getApplicationInfo(pkg, QUERY).flags and ApplicationInfo.FLAG_INSTALLED != 0
    } catch (e: PackageManager.NameNotFoundException) {
        false
    }

    /** For the setup's list: the apps on the phone Paladin hides while the adult filter is on. */
    fun bypassOnPhone(c: Context): List<Map<String, Any>> = bypassApps(c).filter { onPhone(c, it) }
        .map { mapOf("pkg" to it, "label" to label(c, it), "vpn" to vpn(c, it)) }
        .sortedBy { (it["label"] as String).lowercase() }

    private fun linkOpener(c: Context, pkg: String) = c.packageManager.queryIntentActivities(
        Intent(Intent.ACTION_VIEW, Uri.parse("http://example.com/")).addCategory(Intent.CATEGORY_BROWSABLE).setPackage(pkg),
        PackageManager.MATCH_DEFAULT_ONLY,
    ).firstOrNull()?.activityInfo

    /** The browsers on the phone that take Paladin's settings, and the one that opens links now if it's one of
     *  them. */
    fun browsers(c: Context): Map<String, Any?> {
        val list = MANAGED_BROWSERS.filter { onPhone(c, it) && it !in set(c, "blocked") && linkOpener(c, it) != null }
            .map { mapOf("pkg" to it, "label" to label(c, it)) }.sortedBy { (it["label"] as String).lowercase() }
        val now = c.packageManager.resolveActivity(
            Intent(Intent.ACTION_VIEW, Uri.parse("http://example.com/")).addCategory(Intent.CATEGORY_BROWSABLE),
            PackageManager.MATCH_DEFAULT_ONLY,
        )?.activityInfo?.packageName
        return mapOf("apps" to list, "current" to list.firstOrNull { it["pkg"] == now }?.get("pkg"))
    }

    /** Makes one of the browsers that take Paladin's settings the one that opens links. Any of them is as strict
     *  as the others, so it applies at once; Android's own default-apps setting can't change it while Paladin is
     *  the device owner, so More has the same choice. */
    @Synchronized
    fun setBrowser(c: Context, pkg: String): String {
        if (!owner(c)) return "That needs Strong."
        if (pkg !in MANAGED_BROWSERS) return "Paladin can't set that browser up."
        val opener = linkOpener(c, pkg) ?: return "${label(c, pkg)} isn't on this phone."
        val d = dpm(c)
        MANAGED_BROWSERS.forEach { d.clearPackagePersistentPreferredActivities(admin(c), it) }
        val links = IntentFilter(Intent.ACTION_VIEW).apply {
            addCategory(Intent.CATEGORY_DEFAULT)
            addCategory(Intent.CATEGORY_BROWSABLE)
            addDataScheme("http")
            addDataScheme("https")
        }
        d.addPersistentPreferredActivity(admin(c), links, ComponentName(opener.packageName, opener.name))
        return "${label(c, pkg)} opens links now."
    }

    /** The apps that would go around the adult filter, while it's on; none while it's off. */
    private fun filterBypass(c: Context): Set<String> = if (Rules.siteFilterOn(c)) bypassApps(c) else emptySet()

    /** [bypass]: the app would go around the adult filter, which is on. */
    fun allowed(
        c: Context,
        pkg: String,
        rules: Map<String, Long> = customRules(c),
        bypass: Boolean = Rules.siteFilterOn(c) && bypassApp(c, pkg),
    ): Boolean {
        if (pkg == c.packageName || pkg in NEVER_HIDE) return true
        val waited = set(c, "waited_ok")
        if (ruleHours(c, pkg, rules) > 0 && pkg !in waited) return false
        if (listed(c, pkg)) return true
        // A browser Paladin can't set up or a VPN app is allowed only through the allowed list or a request that
        // waited, never by having been on the phone on day one.
        if (bypass && pkg !in waited) return false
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

    /** The allowed list, as "package=signing key": apps that pass at once, installed or reinstalled, even with new
     *  apps blocked, and VPN apps the person uses. An app typed in before it's installed is "package=*" until it
     *  lands, then its key is pinned, so a fake with the same name later waits like any new app. Kept under the
     *  name "trusted", which it had before. */
    private fun listEntries(c: Context): Map<String, String> =
        set(c, "trusted").mapNotNull { e -> e.split('=', limit = 2).takeIf { it.size == 2 }?.let { it[0] to it[1] } }.toMap()

    private fun listed(c: Context, pkg: String): Boolean {
        val pinned = listEntries(c)[pkg] ?: return false
        val key = signer(c, pkg) ?: return false
        if (pinned == "*") {
            setEntry(c, pkg, key)
            return true
        }
        return key == pinned
    }

    @Synchronized
    private fun setEntry(c: Context, pkg: String, key: String?) {
        val entries = set(c, "trusted").filterNot { it.startsWith("$pkg=") }.toMutableSet()
        if (key != null) entries += "$pkg=$key"
        prefs(c).edit().putStringSet("trusted", entries).commit()
    }

    fun allowList(c: Context): List<String> = listEntries(c).keys.sorted()

    /** Whether putting [pkg] on the allowed list changes nothing today: it's on the phone and allowed. */
    fun listAddsNothingNow(c: Context, pkg: String) = installed(c, pkg) && allowed(c, pkg) && pkg !in set(c, "blocked")

    /** Puts an app on the allowed list and allows it. Only reached at once for an app that is already allowed, or
     *  after a request waited (or a parent's PIN, or adb with the approval key). */
    @Synchronized
    fun listAdd(c: Context, pkg: String): String {
        setEntry(c, pkg, signer(c, pkg) ?: "*")
        if (installed(c, pkg)) allow(c, pkg)
        else if (ruleHours(c, pkg) > 0) prefs(c).edit().putStringSet("waited_ok", set(c, "waited_ok").apply { add(pkg) }).commit()
        return "${label(c, pkg)} is on your allowed list."
    }

    /** Takes an app off the allowed list. Stricter, so at once; the copy on the phone stays as it is, and a
     *  reinstall waits like any new app. */
    @Synchronized
    fun listRemove(c: Context, pkg: String): String {
        setEntry(c, pkg, null)
        return "${label(c, pkg)} is off your allowed list."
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

    /** [bypass]: the app would go around the adult filter, which is on. */
    @Synchronized
    fun check(
        c: Context,
        pkg: String,
        rules: Map<String, Long> = customRules(c),
        block: Boolean = Rules.blockInstalls(c),
        bypass: Boolean = Rules.siteFilterOn(c) && bypassApp(c, pkg),
    ) {
        if (!owner(c) || allowed(c, pkg, rules, bypass)) return
        // During a pause only the rules kept in pauses still hide apps.
        if (!Rules.protectionOn(c) && ruleHours(c, pkg, keptRules(c, rules)) == 0L) return
        val ruled = ruleHours(c, pkg, rules) > 0
        if (!ruled && !block && !bypass) return
        val ai = try {
            c.packageManager.getApplicationInfo(pkg, PackageManager.MATCH_UNINSTALLED_PACKAGES)
        } catch (e: PackageManager.NameNotFoundException) {
            return
        }
        if (ai.flags and ApplicationInfo.FLAG_SYSTEM != 0 && !bypass && !ruled) return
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

    fun scan(c: Context, rules: Map<String, Long> = customRules(c), bypass: Set<String> = filterBypass(c)) {
        val block = Rules.blockInstalls(c)
        c.packageManager.getInstalledPackages(0).forEach { check(c, it.packageName, rules, block, it.packageName in bypass) }
        (SYSTEM_BROWSERS + OTHER_BROWSERS).forEach { check(c, it, rules, block, it in bypass) }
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
        val waited = set(c, "waited_ok").apply { if (bypassApp(c, pkg) || ruleHours(c, pkg) > 0) add(pkg) }
        prefs(c).edit().putStringSet("allowed", allowed).putStringSet("blocked", blocked).putStringSet("waited_ok", waited).commit()
        if (owner(c)) dpm(c).setApplicationHidden(admin(c), pkg, false)
        return "${label(c, pkg)} is allowed."
    }

    /** The settings each browser Paladin manages gets, and Tailscale's, through Android's managed configurations.
     *  With the adult filter on: the browser's own secure DNS, proxies, VPN and extensions would each go around the
     *  DNS filter, so they're off; Google searches are SafeSearch; Reddit's adult-content settings are blocked; and
     *  Tailscale may not take over DNS or send everything through another computer. The person's own blocked
     *  sites apply with the filter off too, and in a pause the ones kept in pauses still do. */
    private fun policies(c: Context): Map<String, Map<String, Any>> {
        val on = Rules.protectionOn(c)
        val filter = on && Rules.siteFilterOn(c)
        val rules = customRules(c)
        val sites = (if (on) rules else keptRules(c, rules)).keys.filter { it.startsWith("site:") }.map { it.removePrefix("site:") }.sorted()
        val blocked = sites + if (filter) REDDIT_SETTINGS + TORRENT_SITES else emptyList()
        val out = HashMap<String, Map<String, Any>>()
        for (pkg in MANAGED_BROWSERS) {
            val b = LinkedHashMap<String, Any>()
            if (filter) {
                b["DnsOverHttpsMode"] = "off"
                b["ProxySettings"] = JSONObject().put("ProxyMode", "direct").toString()
                b["ForceGoogleSafeSearch"] = true
                b["ExtensionInstallBlocklist"] = JSONArray(listOf("*")).toString()
                b["ExtensionInstallAllowlist"] = JSONArray(KEPT_EXTENSIONS).toString()
                if (pkg in BRAVE) b["BraveVPNDisabled"] = true
            }
            if (blocked.isNotEmpty()) b["URLBlocklist"] = JSONArray(blocked).toString()
            out[pkg] = b
        }
        out[TAILSCALE] = if (filter) mapOf("UseTailscaleDNSSettings" to "never", "ExitNodesPicker" to "hide") else emptyMap()
        return out
    }

    /** Hands each managed app its settings when they changed, or when the app was installed again (a reinstall
     *  starts with none). */
    @Synchronized
    fun pushPolicies(c: Context) {
        if (!owner(c)) return
        val wanted = policies(c)
        val pm = c.packageManager
        val sig = wanted.toSortedMap().entries.joinToString("|") { (pkg, b) ->
            val since = try {
                pm.getPackageInfo(pkg, PackageManager.MATCH_UNINSTALLED_PACKAGES).firstInstallTime
            } catch (e: PackageManager.NameNotFoundException) {
                0L
            }
            "$pkg@$since:" + b.entries.joinToString(",") { "${it.key}=${it.value}" }
        }
        if (sig == prefs(c).getString("policy_sig", null)) return
        val d = dpm(c)
        for ((pkg, values) in wanted) {
            val b = Bundle()
            for ((k, v) in values) if (v is Boolean) b.putBoolean(k, v) else b.putString(k, v.toString())
            d.setApplicationRestrictions(admin(c), pkg, b)
        }
        prefs(c).edit().putString("policy_sig", sig).commit()
        Log.i(TAG, "browser settings handed over")
    }

    /** Takes every rule off and gives up device owner, so Paladin can be uninstalled like any app. */
    @Synchronized
    fun remove(c: Context) {
        if (!owner(c)) return
        val d = dpm(c)
        d.setUserControlDisabledPackages(admin(c), emptyList())
        set(c, "uninstall_blocked").forEach { d.setUninstallBlocked(admin(c), it, false) }
        (set(c, "blocked") + set(c, "filter_hidden")).forEach { d.setApplicationHidden(admin(c), it, false) }
        d.clearUserRestriction(admin(c), UserManager.DISALLOW_CONFIG_PRIVATE_DNS)
        d.setGlobalPrivateDnsModeOpportunistic(admin(c))
        (MANAGED_BROWSERS + OLD_CONFIGURED + TAILSCALE).forEach { d.setApplicationRestrictions(admin(c), it, Bundle()) }
        MANAGED_BROWSERS.forEach { d.clearPackagePersistentPreferredActivities(admin(c), it) }
        prefs(c).edit().remove("policy_sig").commit()
        d.clearUserRestriction(admin(c), UserManager.DISALLOW_CONFIG_DATE_TIME)
        d.clearUserRestriction(admin(c), UserManager.DISALLOW_FACTORY_RESET)
        for (r in strongRestrictions(c)) d.clearUserRestriction(admin(c), r)
        Tick.cancel(c)
        c.stopService(Intent(c, Watch::class.java))
        prefs(c).edit().putBoolean("released", true).commit()
        d.clearDeviceOwnerApp(c.packageName)
    }

    /** What tapping one of Paladin's notifications does: opens Paladin. */
    fun openApp(c: Context): android.app.PendingIntent {
        val launch = c.packageManager.getLaunchIntentForPackage(c.packageName) ?: Intent(c, MainActivity::class.java)
        launch.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_RESET_TASK_IF_NEEDED)
        return android.app.PendingIntent.getActivity(c, 0, launch, android.app.PendingIntent.FLAG_IMMUTABLE or android.app.PendingIntent.FLAG_UPDATE_CURRENT)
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
        "owner=${owner(c)} guard=${Shield.enabled(c)} on=${Rules.protectionOn(c)} dns=${Dns.active(c)} " +
            "allowed=${set(c, "allowed").size} listed=${allowList(c)} blocked=${set(c, "blocked").sorted()}"
}
