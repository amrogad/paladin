package com.amrogad.paladin

import android.content.Context
import android.net.ConnectivityManager

/**
 * The Standard tier: Paladin installed like any app, without device owner. The site filter is a DNS-only
 * VPN, the accessibility service keeps it from being switched off on a whim, and device admin keeps it
 * from being uninstalled. Honest about its limits: Settings can still switch these off, and the status
 * says so when that happens.
 */
object Standard {
    fun released(c: Context) = Guard.prefs(c).getBoolean("released", false)

    /** Filter on whenever protection is on; off during a pass or pause, and after Remove. */
    fun apply(c: Context) {
        if (Guard.owner(c) || !Rules.load(c).setupDone) return
        val want = !released(c) && Rules.protectionOn(c) && Rules.siteFilterOn(c)
        if (want && !Filter.filtering) Filter.start(c)
        if (!want && Filter.filtering) Filter.stop(c)
    }

    /** Remove, after its wait: everything lets go, so Paladin can be uninstalled like any app. */
    fun release(c: Context) {
        Guard.prefs(c).edit().putBoolean("released", true).commit()
        Filter.stop(c)
        try {
            Guard.dpm(c).removeActiveAdmin(Guard.admin(c))
        } catch (e: SecurityException) {
        }
    }

    /** Strict Private DNS set by hand would answer instead of the filter. */
    private fun privateDnsOverride(c: Context): Boolean {
        val cm = c.getSystemService(ConnectivityManager::class.java)
        val lp = cm.activeNetwork?.let { cm.getLinkProperties(it) } ?: return false
        return lp.isPrivateDnsActive && lp.privateDnsServerName != null
    }

    fun problems(c: Context, v: org.json.JSONObject): List<String> {
        val out = mutableListOf<String>()
        if (released(c) || v.optBoolean("off", false)) return out
        if (Rules.siteFilterOn(c)) {
            if (Filter.consent(c) != null) out += "The site filter needs your OK to run (Android asks once). Open Setup to give it."
            else if (!Filter.filtering) out += "The site filter isn't running. Paladin starts it again; if this stays, check Settings, VPN, Paladin."
            if (privateDnsOverride(c)) out += "Private DNS is set to a server by hand, so it answers instead of Paladin's filter. Set Private DNS to Automatic."
        }
        if (!Shield.enabled(c)) out += "Paladin's accessibility service is off, so it can be switched off in Settings. Turn it back on in Setup."
        if (!Protection.active(c)) out += "Uninstall protection is off, so Paladin can be uninstalled at once. Turn it back on in Setup."
        return out
    }

    fun state(c: Context): Map<String, Any?> = mapOf(
        "filterAllowed" to (Filter.consent(c) == null),
        "filtering" to Filter.filtering,
        "shield" to Shield.enabled(c),
        "protection" to Protection.active(c),
        "released" to released(c),
    )
}
