package com.amrogad.paladin

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.admin.DevicePolicyManager
import android.content.Context
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.os.UserManager
import android.util.Log

/**
 * The adult filter is the phone's Private DNS, pointed at a filtering DNS: the recommended one unless the person
 * typed their own. On Strong Paladin sets it and locks the setting; on Standard the person sets it in Android's
 * settings and Paladin checks it stays that way.
 */
object Dns {
    /** DNS4EU's child filter: adult sites and malware, and it leaves piracy sites open (checked 2026-12-19). */
    const val RECOMMENDED = "child.joindns4.eu"

    /** Mullvad's family filter, recommended until Mullvad shut its public DNS down (it stopped answering by
     *  2026-12-19). A phone still set to it moves to RECOMMENDED, or it would have no DNS at all. */
    const val GONE = "family.dns.mullvad.net"

    /** Free filtering DNS services that block adult sites, RECOMMENDED first (the same list as safeDns in the
     *  app). Moving between them applies at once, so one that stops answering can be swapped right away. */
    val SAFE = listOf(
        RECOMMENDED,
        "adult-filter-dns.cleanbrowsing.org",
        "family.cloudflare-dns.com",
        "family.adguard-dns.com",
    )
    /** A host name such as dns.example.com: lowercase labels, and a last label that starts with a letter, so an
     *  IP address doesn't count. */
    private val NAME = Regex("^([a-z0-9]([a-z0-9-]*[a-z0-9])?\\.)+[a-z]([a-z0-9-]*[a-z0-9])?$")

    fun valid(host: String) = host.length <= 253 && NAME.matches(host)

    /** The filter this phone should use, or null when the adult filter is off or everything is paused. */
    fun wanted(c: Context): String? =
        if (Rules.protectionOn(c) && Rules.siteFilterOn(c) && !Standard.released(c)) Rules.load(c).dnsHost else null

    /** The Private DNS name the current network really uses, or null when Private DNS isn't on. */
    fun active(c: Context): String? {
        val cm = c.getSystemService(ConnectivityManager::class.java) ?: return null
        val lp = cm.getLinkProperties(cm.activeNetwork ?: return null) ?: return null
        return lp.privateDnsServerName?.lowercase()
    }

    /** Whether the phone has a network at all, so a missing filter isn't reported while offline. */
    fun online(c: Context) = c.getSystemService(ConnectivityManager::class.java)?.activeNetwork != null

    /** Whether Android's Private DNS is set to this phone's filter right now. */
    fun matches(c: Context) = active(c) == Rules.load(c).dnsHost

    /** Strong: Private DNS follows the rules, locked while the filter is on, back to Android's default otherwise. */
    fun force(c: Context) {
        if (!Guard.owner(c)) return
        val d = Guard.dpm(c)
        val admin = Guard.admin(c)
        val host = wanted(c)
        if (host != null) {
            d.addUserRestriction(admin, UserManager.DISALLOW_CONFIG_PRIVATE_DNS)
            // Android tests the name before taking it, which can take seconds, so it runs off this thread. A
            // network that blocks it makes the call fail; the guard's next tick tries again. The mode counts too:
            // Private DNS switched off or to automatic keeps the old name.
            val set = d.getGlobalPrivateDnsMode(admin) == DevicePolicyManager.PRIVATE_DNS_MODE_PROVIDER_HOSTNAME &&
                d.getGlobalPrivateDnsHost(admin) == host
            if (!set) {
                Thread {
                    try {
                        val result = d.setGlobalPrivateDnsModeSpecifiedHost(admin, host)
                        if (result != 0) Log.i(Guard.TAG, "Private DNS not taken yet ($result)")
                    } catch (e: RuntimeException) {
                        Log.w(Guard.TAG, "setting Private DNS", e)
                    }
                }.start()
            }
        } else {
            d.clearUserRestriction(admin, UserManager.DISALLOW_CONFIG_PRIVATE_DNS)
            if (d.getGlobalPrivateDnsHost(admin) != null) d.setGlobalPrivateDnsModeOpportunistic(admin)
        }
    }

    /** Every 30 seconds from the guard: Strong re-sets a filter that didn't take, and a network that blocks the
     *  filter (no internet with it) gets one notice saying what to do. */
    fun tick(c: Context) {
        force(c)
        recheck(c)
        val host = wanted(c)
        val cm = c.getSystemService(ConnectivityManager::class.java) ?: return
        val net = cm.activeNetwork
        val p = Guard.prefs(c)
        val caps = net?.let { cm.getNetworkCapabilities(it) }
        val stuck = host != null && net != null && active(c) == host && caps != null &&
            caps.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET) && !caps.hasCapability(NetworkCapabilities.NET_CAPABILITY_VALIDATED)
        val nm = c.getSystemService(NotificationManager::class.java)
        if (!stuck) {
            if (p.getInt("dns_stuck", 0) > 0) {
                p.edit().putInt("dns_stuck", 0).apply()
                nm.cancel(NOTICE)
            }
            return
        }
        val ticks = p.getInt("dns_stuck", 0) + 1
        p.edit().putInt("dns_stuck", ticks).apply()
        // Two ticks in a row (about a minute), once per network.
        if (ticks != 2) return
        // A name that resolves on this network went through the filter (Private DNS is strict), so the filter is
        // fine and the network itself isn't passing traffic, like mobile data with no balance left: not Paladin's
        // to report.
        Thread {
            val answers = try {
                net.getAllByName("connectivitycheck.gstatic.com").isNotEmpty()
            } catch (e: Exception) {
                false
            }
            if (!answers) notice(c, nm, R.string.network_blocks_filter, R.string.network_blocks_filter_body)
        }.start()
    }

    @Volatile private var checking = false

    /** A typed filter passed a check when it was picked, and is asked again right after it's set and every 6 hours
     *  after that: one that stopped blocking adult sites is swapped for the recommended one, which is stricter, so
     *  at once. */
    private fun recheck(c: Context) {
        val host = wanted(c) ?: return
        if (host in SAFE || checking || !online(c)) return
        val p = Guard.prefs(c)
        val now = System.currentTimeMillis()
        if (p.getString("dns_checked", null) == host && now - p.getLong("dns_checked_at", 0) < 6 * 3600_000L) return
        checking = true
        p.edit().putString("dns_checked", host).putLong("dns_checked_at", now).apply()
        Thread {
            try {
                if (DnsCheck.check(host) == DnsCheck.Verdict.OPEN && Rules.load(c).dnsHost == host) {
                    Rules.save(c, Rules.load(c).copy(dnsHost = RECOMMENDED))
                    Log.i(Guard.TAG, "the typed DNS stopped blocking adult sites, back to the recommended one")
                    force(c)
                    notice(c, c.getSystemService(NotificationManager::class.java), R.string.dns_stopped, R.string.dns_stopped_body)
                }
            } finally {
                checking = false
            }
        }.start()
    }

    private fun notice(c: Context, nm: NotificationManager, title: Int, body: Int) {
        nm.createNotificationChannel(NotificationChannel("network", c.getString(R.string.network_channel), NotificationManager.IMPORTANCE_DEFAULT))
        val n = Notification.Builder(c, "network")
            .setSmallIcon(android.R.drawable.ic_dialog_alert)
            .setContentTitle(c.getString(title))
            .setContentText(c.getString(body))
            .setStyle(Notification.BigTextStyle().bigText(c.getString(body)))
            .setContentIntent(Guard.openApp(c))
            .setAutoCancel(true)
            .build()
        try {
            nm.notify(NOTICE, n)
        } catch (e: SecurityException) {
        }
    }

    private const val NOTICE = 4
}
