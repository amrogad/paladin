package com.amrogad.paladin

import android.content.Context

/**
 * The Standard tier: Paladin installed like any app, without device owner. The adult filter is the Private DNS
 * the person sets in Android's settings; the guard that keeps it and Paladin from being switched off on a whim is
 * the accessibility service; device admin keeps Paladin from being uninstalled. Honest about its limits: Settings
 * can still switch these off, and the status says so when that happens.
 */
object Standard {
    fun released(c: Context) = Guard.prefs(c).getBoolean("released", false)

    /** Remove, after its wait: everything lets go, so Paladin can be uninstalled like any app. */
    fun release(c: Context) {
        Guard.prefs(c).edit().putBoolean("released", true).commit()
        try {
            Guard.dpm(c).removeActiveAdmin(Guard.admin(c))
        } catch (e: SecurityException) {
        }
    }

    fun problems(c: Context, v: org.json.JSONObject): List<String> {
        val out = mutableListOf<String>()
        if (released(c) || v.optBoolean("off", false)) return out
        if (Dns.wanted(c) != null && Dns.online(c) && !Dns.matches(c)) out += "Private DNS isn't set to ${Rules.load(c).dnsHost}, so adult sites aren't filtered. Set it in Android's settings."
        if (!Shield.enabled(c)) out += "Paladin's guard is off in Android's accessibility settings, so Paladin can be switched off in Settings."
        if (!Protection.active(c)) out += "Uninstall protection is off, so Paladin can be uninstalled at once."
        return out
    }

    fun state(c: Context): Map<String, Any?> = mapOf(
        "shield" to Shield.enabled(c),
        "dnsSet" to Dns.matches(c),
        // The filter is wanted and the phone is online, but Android's Private DNS isn't set to it.
        "dnsMissing" to (Dns.wanted(c) != null && Dns.online(c) && !Dns.matches(c)),
        "protection" to Protection.active(c),
        "released" to released(c),
    )
}
