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
import org.json.JSONArray
import org.json.JSONObject

/** Everything Paladin enforces on the phone. It only works while Paladin is the device owner. */
object Guard {
    const val TAG = "Paladin"
    private val WORK = listOf("com.amrogad.", "com.example.")
    const val DNS = "family.dns.mullvad.net"
    const val BACKUP_DNS = "family.adguard-dns.com"
    val LOCKED = listOf("com.brave.browser", "org.cygnusx1.continuum")

    private const val DAY = 24 * 60 * 60 * 1000L
    private val WEEK_APPS = listOf(
        "reddit", "snapchat", "com.laurencedawson", "free.reddit.news", "ml.docilealligator", "org.quantumbadger",
        "me.ccrama", "com.onelouder.baconreader", "com.andrewshu.android", "com.rubenmayayo",
    )

    fun admin(c: Context) = ComponentName(c, Admin::class.java)
    fun dpm(c: Context): DevicePolicyManager = c.getSystemService(DevicePolicyManager::class.java)
    fun prefs(c: Context): SharedPreferences = c.getSharedPreferences("guard", Context.MODE_PRIVATE)
    fun owner(c: Context) = dpm(c).isDeviceOwnerApp(c.packageName)

    private fun set(c: Context, key: String): MutableSet<String> = HashSet(prefs(c).getStringSet(key, emptySet()) ?: emptySet())

    @Synchronized
    fun setup(c: Context) {
        if (!owner(c)) return
        if (!prefs(c).getBoolean("baseline", false)) {
            val all = set(c, "allowed")
            c.packageManager.getInstalledPackages(0).forEach { all.add(it.packageName) }
            prefs(c).edit().putStringSet("allowed", all).putBoolean("baseline", true).commit()
        }
        val d = dpm(c)
        d.setUserControlDisabledPackages(admin(c), LOCKED + c.packageName)
        LOCKED.forEach { d.setUninstallBlocked(admin(c), it, true) }
        d.setShortSupportMessage(admin(c), "Paladin blocked this.")
        d.setApplicationRestrictions(admin(c), "com.brave.browser", Bundle().apply { putString("DnsOverHttpsMode", "off") })
        d.addUserRestriction(admin(c), UserManager.DISALLOW_CONFIG_PRIVATE_DNS)
        val app = c.applicationContext
        Thread {
            val r = dpm(app).setGlobalPrivateDnsModeSpecifiedHost(admin(app), DNS)
            Log.i(TAG, "private dns $DNS result $r")
        }.start()
        scan(c)
        c.startForegroundService(Intent(c, Watch::class.java))
    }

    /** Falls back to the second filter when the first stops answering, and tries the first again every 15 minutes. */
    @Synchronized
    fun dnsTick(c: Context) {
        if (!owner(c)) return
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

    @Synchronized
    fun check(c: Context, pkg: String) {
        if (!owner(c) || allowed(c, pkg)) return
        val ai = try {
            c.packageManager.getApplicationInfo(pkg, PackageManager.MATCH_UNINSTALLED_PACKAGES)
        } catch (e: PackageManager.NameNotFoundException) {
            return
        }
        if (ai.flags and ApplicationInfo.FLAG_SYSTEM != 0) return
        dpm(c).setApplicationHidden(admin(c), pkg, true)
        val blocked = set(c, "blocked").apply { add(pkg) }
        prefs(c).edit().putStringSet("blocked", blocked).commit()
        Log.i(TAG, "blocked $pkg")
    }

    fun scan(c: Context) = c.packageManager.getInstalledPackages(0).forEach { check(c, it.packageName) }

    @Synchronized
    fun allow(c: Context, pkg: String): String {
        val allowed = set(c, "allowed").apply { add(pkg) }
        val blocked = set(c, "blocked").apply { remove(pkg) }
        prefs(c).edit().putStringSet("allowed", allowed).putStringSet("blocked", blocked).commit()
        val shown = owner(c) && dpm(c).setApplicationHidden(admin(c), pkg, false)
        return "allowed $pkg" + if (shown) ", unhidden" else ""
    }

    fun label(c: Context, pkg: String): String = try {
        val pm = c.packageManager
        pm.getApplicationLabel(pm.getApplicationInfo(pkg, PackageManager.MATCH_UNINSTALLED_PACKAGES)).toString()
    } catch (e: PackageManager.NameNotFoundException) {
        pkg
    }

    // ---- the time lock for letting a blocked app back in ----

    fun waitFor(pkg: String): Long = if (WEEK_APPS.any { pkg.contains(it) } && pkg != "org.cygnusx1.continuum") 7 * DAY else DAY

    private fun requests(c: Context): JSONArray = JSONArray(prefs(c).getString("requests", "[]"))

    private fun saveRequests(c: Context, a: JSONArray) = prefs(c).edit().putString("requests", a.toString()).commit()

    /** Asking again never resets the clock. */
    @Synchronized
    fun ask(c: Context, pkg: String): JSONObject {
        val all = requests(c)
        for (i in 0 until all.length()) {
            val r = all.getJSONObject(i)
            if (r.getString("pkg") == pkg) return r
        }
        val now = System.currentTimeMillis()
        val id = prefs(c).getInt("next_id", 1)
        val r = JSONObject().put("id", id).put("pkg", pkg).put("created", now).put("ready", now + waitFor(pkg))
        all.put(r)
        saveRequests(c, all)
        prefs(c).edit().putInt("next_id", id + 1).commit()
        return r
    }

    @Synchronized
    fun cancel(c: Context, id: Int) {
        val all = requests(c)
        val keep = JSONArray()
        for (i in 0 until all.length()) if (all.getJSONObject(i).getInt("id") != id) keep.put(all.getJSONObject(i))
        saveRequests(c, keep)
    }

    /** Lets the app back in only once its wait is over. */
    @Synchronized
    fun go(c: Context, id: Int): String {
        val all = requests(c)
        for (i in 0 until all.length()) {
            val r = all.getJSONObject(i)
            if (r.getInt("id") != id) continue
            if (r.getLong("ready") > System.currentTimeMillis()) return "Not yet."
            cancel(c, id)
            return allow(c, r.getString("pkg"))
        }
        return "No such request."
    }

    fun status(c: Context): Map<String, Any?> {
        val reqs = requests(c)
        val waiting = (0 until reqs.length()).map { i ->
            val r = reqs.getJSONObject(i)
            mapOf("id" to r.getInt("id"), "pkg" to r.getString("pkg"), "label" to label(c, r.getString("pkg")), "ready" to r.getLong("ready"))
        }
        val blocked = set(c, "blocked").sorted().map { mapOf("pkg" to it, "label" to label(c, it)) }
        return mapOf(
            "owner" to owner(c),
            "dns" to if (owner(c)) dpm(c).getGlobalPrivateDnsHost(admin(c)) else null,
            "locked" to LOCKED.map { label(c, it) },
            "blocked" to blocked,
            "requests" to waiting,
        )
    }

    fun statusText(c: Context): String =
        "owner=${owner(c)} dns=${dpm(c).getGlobalPrivateDnsHost(admin(c))} baseline=${prefs(c).getBoolean("baseline", false)} " +
            "allowed=${set(c, "allowed").size} blocked=${set(c, "blocked").sorted()}"
}
