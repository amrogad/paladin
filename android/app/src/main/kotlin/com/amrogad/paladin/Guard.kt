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
import android.os.Bundle
import android.os.UserManager
import android.util.Log

/** Applies the rules to the phone. It only works while Paladin is the device owner. */
object Guard {
    const val TAG = "Paladin"
    private val WORK = listOf("com.amrogad.", "com.example.")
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
    /** enhanced-h264ify and SponsorBlock. */
    private val BROWSER_EXTENSIONS = listOf("omkfmpieigblcllmkgbflkikinpkodlk", "mnjggcdmjocbbbhaepdhchncahnbgone")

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

    fun admin(c: Context) = ComponentName(c, Admin::class.java)
    fun dpm(c: Context): DevicePolicyManager = c.getSystemService(DevicePolicyManager::class.java)
    fun prefs(c: Context): SharedPreferences = c.getSharedPreferences("guard", Context.MODE_PRIVATE)
    fun owner(c: Context) = dpm(c).isDeviceOwnerApp(c.packageName)

    fun set(c: Context, key: String): MutableSet<String> = HashSet(prefs(c).getStringSet(key, emptySet()) ?: emptySet())

    @Synchronized
    fun setup(c: Context) {
        if (!owner(c)) return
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
        d.setAutoTimeEnabled(admin(c), true)
        Core.ensureOpen(c)
        apply(c)
        c.startForegroundService(Intent(c, Watch::class.java))
    }

    /** Puts the phone in line with the current rules: everything on, or everything off during a pass or pause. */
    @Synchronized
    fun apply(c: Context) {
        if (!owner(c)) return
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
            if (bad >= 2 && host == DNS) {
                val r = dpm(c).setGlobalPrivateDnsModeSpecifiedHost(admin(c), BACKUP_DNS)
                p.edit().putInt("dns_bad", 0).putLong("dns_backup_at", now).apply()
                Log.i(TAG, "dns down, backup result $r")
            }
            return
        }
        p.edit().putInt("dns_bad", 0).apply()
        if (host == BACKUP_DNS && now - p.getLong("dns_backup_at", 0) > 15 * 60 * 1000) {
            val r = dpm(c).setGlobalPrivateDnsModeSpecifiedHost(admin(c), DNS)
            p.edit().putLong("dns_backup_at", now).apply()
            Log.i(TAG, "dns retry main result $r")
        }
    }

    fun allowed(c: Context, pkg: String) =
        pkg == c.packageName || WORK.any { pkg.startsWith(it) } || set(c, "allowed").contains(pkg)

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
        if (ai.flags and ApplicationInfo.FLAG_SYSTEM != 0 && pkg !in SYSTEM_BROWSERS) return
        dpm(c).setApplicationHidden(admin(c), pkg, true)
        val blocked = set(c, "blocked").apply { add(pkg) }
        prefs(c).edit().putStringSet("blocked", blocked).commit()
        Log.i(TAG, "blocked $pkg")
    }

    fun scan(c: Context) {
        c.packageManager.getInstalledPackages(0).forEach { check(c, it.packageName) }
        SYSTEM_BROWSERS.forEach { check(c, it) }
        set(c, "blocked").forEach { dpm(c).setApplicationHidden(admin(c), it, true) }
    }

    /** Takes an app back off the allowed list, so it's hidden again like any new app. */
    @Synchronized
    fun disallow(c: Context, pkg: String): String {
        prefs(c).edit().putStringSet("allowed", set(c, "allowed").apply { remove(pkg) }).commit()
        check(c, pkg)
        return "${label(c, pkg)} is blocked again."
    }

    @Synchronized
    fun allow(c: Context, pkg: String): String {
        val allowed = set(c, "allowed").apply { add(pkg) }
        val blocked = set(c, "blocked").apply { remove(pkg) }
        prefs(c).edit().putStringSet("allowed", allowed).putStringSet("blocked", blocked).commit()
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
