package com.amrogad.paladin

import android.app.admin.DevicePolicyManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.os.Build
import android.os.Bundle
import android.os.UserManager
import android.util.Log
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
    /** Reddit clients other than our Continuum, and Snapchat: hidden until a request has waited a week
     *  even when they were on the phone before Paladin. */
    val WEEK_APPS = listOf(
        "reddit", "snapchat", "com.laurencedawson", "free.reddit.news", "ml.docilealligator", "org.quantumbadger",
        "me.ccrama", "com.onelouder.baconreader", "com.andrewshu.android", "com.rubenmayayo",
    )
    const val CONTINUUM = "org.cygnusx1.continuum"
    /** Never hidden, even when an update makes them look new: every in-app browser and sign-in needs them. */
    private val NEVER_HIDE = setOf(
        "com.google.android.webview", "com.android.webview", "com.google.android.trichromelibrary",
        "com.google.android.gms", "com.android.vending", "com.google.android.gsf",
    )
    /** The two family filters by address, for testing whether this network lets them through. */
    private const val DNS_IP = "194.242.2.6"
    private const val BACKUP_DNS_IP = "94.140.14.15"
    private const val SWEEP = 15 * 60 * 1000L
    const val DNS = "family.dns.mullvad.net"
    const val BACKUP_DNS = "family.adguard-dns.com"
    const val BROWSER = "net.quetta.browser"
    const val EDGE = "com.microsoft.emmx"
    const val TAILSCALE = "com.tailscale.ipn"
    /** Browsers that ship with phones. They're system apps, so the new-app check skips them; these stay hidden
     *  unless allowed by name, even when Play reinstalls or Settings re-enables them. */
    private val SYSTEM_BROWSERS = setOf(
        "com.android.chrome", "com.mi.globalbrowser", "com.android.browser", "com.sec.android.app.sbrowser",
        "com.heytap.browser", "com.huawei.browser", "com.hihonor.baidu.browser", "com.opera.browser",
    )
    /** Reddit's adult-content settings, and the old site that has no NSFW hiding. */
    private const val REDDIT_BLOCKS = """["reddit.com/settings","reddit.com/prefs","reddit.com/over18","old.reddit.com","np.reddit.com","i.reddit.com"]"""
    /** enhanced-h264ify, SponsorBlock and uBlock Origin (Quetta's own blocker is weak). */
    private val BROWSER_EXTENSIONS = listOf("omkfmpieigblcllmkgbflkikinpkodlk", "mnjggcdmjocbbbhaepdhchncahnbgone", "cjpalhdlnbpafiamejdnhcphjbkeiagm")

    /** What each browser is told: no secure DNS of its own, and no extensions beyond the ones picked here,
     *  since an extension could carry a proxy past the DNS filter. */
    private fun browserConfig(): Map<String, Bundle> = mapOf(
        BROWSER to Bundle().apply {
            putString("DnsOverHttpsMode", "off")
            putString("ExtensionInstallBlocklist", """["*"]""")
            putString("ExtensionInstallAllowlist", BROWSER_EXTENSIONS.joinToString(",", "[", "]") { "\"$it\"" })
            putString("URLBlocklist", REDDIT_BLOCKS)
            // A proxy set in Wi-Fi settings would resolve names itself, past the DNS filter.
            putString("ProxyMode", "direct")
        },
        EDGE to Bundle().apply {
            putString("DnsOverHttpsMode", "off")
            putString("ExtensionSettings", """{"*":{"installation_mode":"blocked"}}""")
            putString("URLBlocklist", REDDIT_BLOCKS)
            putString("ProxyMode", "direct")
        },
        // Tailscale stays for work, but it may not take over DNS or send traffic out through an exit node.
        TAILSCALE to Bundle().apply {
            putString("UseTailscaleDNSSettings", "never")
            putString("ExitNodesPicker", "hide")
        },
    )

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
        if (!owner(c)) {
            Standard.apply(c)
            Tick.schedule(c)
            // The guard's 30-second round also brings the Standard filter back the moment a pass ends.
            if (Rules.load(c).setupDone && !Standard.released(c)) {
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
            prefs(c).edit().putStringSet("allowed", all).putBoolean("baseline", true).commit()
        }
        pruneAllowed(c)
        val d = dpm(c)
        d.setShortSupportMessage(admin(c), "Paladin blocked this.")
        browserConfig().forEach { (pkg, config) -> d.setApplicationRestrictions(admin(c), pkg, config) }
        d.addUserRestriction(admin(c), UserManager.DISALLOW_CONFIG_PRIVATE_DNS)
        // The time lock counts on the clock, so the date and time can't be changed by hand.
        d.addUserRestriction(admin(c), UserManager.DISALLOW_CONFIG_DATE_TIME)
        // A factory reset would remove Paladin without the 24-hour wait that removing it takes.
        d.addUserRestriction(admin(c), UserManager.DISALLOW_FACTORY_RESET)
        // Safe mode starts the phone without Paladin; another user, a private space or a clone of an app
        // would be a phone inside the phone with none of these rules.
        for (r in strongRestrictions(c)) d.addUserRestriction(admin(c), r)
        d.setAutoTimeEnabled(admin(c), true)
        // Paladin's own messages (a network that blocks the filter) need this on Android 13 and later.
        if (Build.VERSION.SDK_INT >= 33) {
            d.setPermissionGrantState(admin(c), c.packageName, android.Manifest.permission.POST_NOTIFICATIONS, DevicePolicyManager.PERMISSION_GRANT_STATE_GRANTED)
        }
        Core.ensureOpen(c)
        apply(c)
        c.startForegroundService(Intent(c, Watch::class.java))
        Tick.schedule(c)
    }

    /** The Strong-tier restrictions beyond Private DNS, the clock and factory reset. A VPN set up in Settings
     *  would skip the DNS filter, but Tailscale is allowed for work, so VPN setup is only
     *  locked while Tailscale isn't on the phone. */
    private fun strongRestrictions(c: Context): List<String> {
        val list = mutableListOf(
            UserManager.DISALLOW_SAFE_BOOT,
            UserManager.DISALLOW_ADD_USER,
            UserManager.DISALLOW_ADD_MANAGED_PROFILE,
            UserManager.DISALLOW_USER_SWITCH,
        )
        if (Build.VERSION.SDK_INT >= 34) list += "no_add_clone_profile"
        if (Build.VERSION.SDK_INT >= 35) list += UserManager.DISALLOW_ADD_PRIVATE_PROFILE
        if (!installed(c, TAILSCALE)) list += UserManager.DISALLOW_CONFIG_VPN
        return list
    }

    private fun installed(c: Context, pkg: String) = try {
        c.packageManager.getApplicationInfo(pkg, PackageManager.MATCH_UNINSTALLED_PACKAGES)
        true
    } catch (e: PackageManager.NameNotFoundException) {
        false
    }

    /** A browser that comes back (reinstalled) gets its managed settings again. */
    fun reconfigure(c: Context, pkg: String) {
        if (!owner(c)) return
        browserConfig()[pkg]?.let { dpm(c).setApplicationRestrictions(admin(c), pkg, it) }
    }

    /** Every 15 minutes, and when the app opens: everything is put back in line, a full sweep included. */
    @Synchronized
    fun sweep(c: Context) {
        if (!owner(c)) return
        prefs(c).edit().putLong("swept_at", System.currentTimeMillis()).apply()
        pruneAllowed(c)
        browserConfig().forEach { (pkg, config) -> dpm(c).setApplicationRestrictions(admin(c), pkg, config) }
        for (r in strongRestrictions(c)) dpm(c).addUserRestriction(admin(c), r)
        apply(c)
    }

    fun sweepDue(c: Context) = System.currentTimeMillis() - prefs(c).getLong("swept_at", 0) > SWEEP

    /** Puts the phone in line with the current rules: everything on, or everything off during a pass or pause. */
    @Synchronized
    fun apply(c: Context) {
        if (!owner(c)) {
            Standard.apply(c)
            return
        }
        val r = Rules.load(c)
        val on = Rules.protectionOn(c)
        val d = dpm(c)
        val protectedApps = if (on) r.protectedApps else emptyList()
        d.setUserControlDisabledPackages(admin(c), protectedApps + c.packageName)
        val wasProtected = set(c, "uninstall_blocked")
        (wasProtected - protectedApps.toSet()).forEach { d.setUninstallBlocked(admin(c), it, false) }
        protectedApps.forEach { d.setUninstallBlocked(admin(c), it, true) }
        prefs(c).edit().putStringSet("uninstall_blocked", protectedApps.toSet()).commit()
        val wantDns = on && Rules.siteFilterOn(c)
        val host = d.getGlobalPrivateDnsHost(admin(c))
        val app = c.applicationContext
        if (wantDns && host != DNS && host != BACKUP_DNS) {
            Thread {
                val res = dpm(app).setGlobalPrivateDnsModeSpecifiedHost(admin(app), DNS)
                Log.i(TAG, "private dns $DNS result $res")
            }.start()
        } else if (!wantDns && host != null) {
            d.setGlobalPrivateDnsModeOpportunistic(admin(c))
        }
        if (on && r.blockInstalls) {
            scan(c)
        } else {
            set(c, "blocked").forEach { d.setApplicationHidden(admin(c), it, false) }
        }
    }

    /** Falls back to the second filter when the first stops answering, and tries the first again every 15 minutes. */
    @Synchronized
    fun dnsTick(c: Context) {
        if (!owner(c) || !Rules.protectionOn(c) || !Rules.siteFilterOn(c)) return
        val current = dpm(c).getGlobalPrivateDnsHost(admin(c))
        if (current != DNS && current != BACKUP_DNS) {
            // Lost after a pass that ended offline, or a set that failed: put the filter back.
            val r = dpm(c).setGlobalPrivateDnsModeSpecifiedHost(admin(c), DNS)
            Log.i(TAG, "private dns was $current, set back: $r")
            return
        }
        val cm = c.getSystemService(ConnectivityManager::class.java)
        val n = cm.activeNetwork ?: return
        cm.getLinkProperties(n) ?: return
        val host = dpm(c).getGlobalPrivateDnsHost(admin(c))
        val now = System.currentTimeMillis()
        val p = prefs(c)
        val ok = cm.getNetworkCapabilities(n)?.hasCapability(NetworkCapabilities.NET_CAPABILITY_VALIDATED) == true
        if (!ok) {
            val bad = p.getInt("dns_bad", 0) + 1
            p.edit().putInt("dns_bad", bad).apply()
            if (bad < 2) return
            // A plain outage changes nothing. Only when the filter itself can't be reached does the backup
            // take over, and a network that blocks both (some hotel and office Wi-Fi) gets a message: the
            // phone stays filtered rather than open.
            val mainUp = reachable(n, DNS_IP, 853)
            val backupUp = reachable(n, BACKUP_DNS_IP, 853)
            when {
                host == DNS && !mainUp && backupUp -> {
                    val r = dpm(c).setGlobalPrivateDnsModeSpecifiedHost(admin(c), BACKUP_DNS)
                    p.edit().putInt("dns_bad", 0).putLong("dns_backup_at", now).apply()
                    Log.i(TAG, "dns down, backup result $r")
                }
                !mainUp && !backupUp && reachable(n, "1.1.1.1", 443) -> tellBlockedNetwork(c)
            }
            return
        }
        p.edit().putInt("dns_bad", 0).putBoolean("told_blocked", false).apply()
        if (host == BACKUP_DNS && now - p.getLong("dns_backup_at", 0) > 15 * 60 * 1000) {
            val r = dpm(c).setGlobalPrivateDnsModeSpecifiedHost(admin(c), DNS)
            p.edit().putLong("dns_backup_at", now).apply()
            Log.i(TAG, "dns retry main result $r")
        }
    }

    private fun reachable(n: android.net.Network, ip: String, port: Int): Boolean = try {
        n.socketFactory.createSocket().use { s ->
            s.connect(java.net.InetSocketAddress(java.net.InetAddress.getByName(ip), port), 3000)
            true
        }
    } catch (e: Exception) {
        false
    }

    /** Once per network: this network blocks the filter, so the phone has no internet here. */
    private fun tellBlockedNetwork(c: Context) {
        val p = prefs(c)
        if (p.getBoolean("told_blocked", false)) return
        p.edit().putBoolean("told_blocked", true).apply()
        val nm = c.getSystemService(android.app.NotificationManager::class.java)
        nm.createNotificationChannel(android.app.NotificationChannel("network", "Network problems", android.app.NotificationManager.IMPORTANCE_DEFAULT))
        val n = android.app.Notification.Builder(c, "network")
            .setSmallIcon(android.R.drawable.ic_lock_lock)
            .setContentTitle("This network blocks Paladin's filter")
            .setContentText("So there's no internet here. Use mobile data, or start a pass if you need this network.")
            .setStyle(android.app.Notification.BigTextStyle().bigText("So there's no internet here. Use mobile data, or start a pass if you need this network."))
            .setAutoCancel(true)
            .build()
        try {
            nm.notify(2, n)
        } catch (e: SecurityException) {
            Log.w(TAG, "no notification permission", e)
        }
    }

    fun allowed(c: Context, pkg: String): Boolean {
        if (pkg == c.packageName || pkg in NEVER_HIDE) return true
        // Allowed only through a request that waited, never by having been on the phone on day one.
        if ((pkg in OTHER_BROWSERS || pkg in SYSTEM_BROWSERS) && pkg !in set(c, "waited_ok")) return false
        if (isWeekApp(pkg) && pkg !in set(c, "waited_ok")) return false
        if (trustedSigner(c, pkg)) return true
        return set(c, "allowed").contains(pkg)
    }

    fun isWeekApp(pkg: String) = pkg != CONTINUUM && WEEK_APPS.any { pkg.contains(it) }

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
    fun check(c: Context, pkg: String) {
        if (!owner(c) || allowed(c, pkg)) return
        if (!Rules.protectionOn(c) || !Rules.load(c).blockInstalls) return
        val ai = try {
            c.packageManager.getApplicationInfo(pkg, PackageManager.MATCH_UNINSTALLED_PACKAGES)
        } catch (e: PackageManager.NameNotFoundException) {
            return
        }
        if (ai.flags and ApplicationInfo.FLAG_SYSTEM != 0 && pkg !in SYSTEM_BROWSERS && pkg !in OTHER_BROWSERS) return
        dpm(c).setApplicationHidden(admin(c), pkg, true)
        val blocked = set(c, "blocked").apply { add(pkg) }
        prefs(c).edit().putStringSet("blocked", blocked).commit()
        Log.i(TAG, "blocked $pkg")
    }

    fun scan(c: Context) {
        c.packageManager.getInstalledPackages(0).forEach { check(c, it.packageName) }
        SYSTEM_BROWSERS.forEach { check(c, it) }
        OTHER_BROWSERS.forEach { check(c, it) }
        set(c, "blocked").forEach { dpm(c).setApplicationHidden(admin(c), it, true) }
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
        val waited = set(c, "waited_ok").apply { if (pkg in OTHER_BROWSERS || pkg in SYSTEM_BROWSERS || isWeekApp(pkg)) add(pkg) }
        prefs(c).edit().putStringSet("allowed", allowed).putStringSet("blocked", blocked).putStringSet("waited_ok", waited).commit()
        if (owner(c)) dpm(c).setApplicationHidden(admin(c), pkg, false)
        return "${label(c, pkg)} is allowed."
    }

    /** Takes every rule off and gives up device owner, so Paladin can be uninstalled like any app. */
    @Synchronized
    fun remove(c: Context) {
        if (!owner(c)) return
        val d = dpm(c)
        d.setUserControlDisabledPackages(admin(c), emptyList())
        set(c, "uninstall_blocked").forEach { d.setUninstallBlocked(admin(c), it, false) }
        set(c, "blocked").forEach { d.setApplicationHidden(admin(c), it, false) }
        d.setGlobalPrivateDnsModeOpportunistic(admin(c))
        d.clearUserRestriction(admin(c), UserManager.DISALLOW_CONFIG_PRIVATE_DNS)
        d.clearUserRestriction(admin(c), UserManager.DISALLOW_CONFIG_DATE_TIME)
        d.clearUserRestriction(admin(c), UserManager.DISALLOW_FACTORY_RESET)
        for (r in strongRestrictions(c) + UserManager.DISALLOW_CONFIG_VPN) d.clearUserRestriction(admin(c), r)
        Tick.cancel(c)
        browserConfig().keys.forEach { d.setApplicationRestrictions(admin(c), it, Bundle()) }
        c.stopService(Intent(c, Watch::class.java))
        d.clearDeviceOwnerApp(c.packageName)
    }

    fun label(c: Context, pkg: String): String = try {
        val pm = c.packageManager
        pm.getApplicationLabel(pm.getApplicationInfo(pkg, PackageManager.MATCH_UNINSTALLED_PACKAGES)).toString()
    } catch (e: PackageManager.NameNotFoundException) {
        pkg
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
        "owner=${owner(c)} dns=${dpm(c).getGlobalPrivateDnsHost(admin(c))} on=${Rules.protectionOn(c)} " +
            "allowed=${set(c, "allowed").size} blocked=${set(c, "blocked").sorted()}"
}
