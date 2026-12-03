package com.amrogad.paladin

import android.content.Context

/**
 * The Standard tier: Paladin installed like any app, without device owner. The site filter and the guard that
 * keeps it from being switched off on a whim are the accessibility service; device admin keeps Paladin from
 * being uninstalled. Honest about its limits: Settings can still switch these off, and the status says so when
 * that happens.
 */
object Standard {
    fun released(c: Context) = Guard.prefs(c).getBoolean("released", false)

    /** The filter reads the rules again; it switches itself off during a pause and after Remove. */
    fun apply(c: Context) {
        if (Guard.owner(c) || !Rules.load(c).setupDone) return
        Shield.changed()
    }

    /** Remove, after its wait: everything lets go, so Paladin can be uninstalled like any app. */
    fun release(c: Context) {
        Guard.prefs(c).edit().putBoolean("released", true).commit()
        Shield.changed()
        try {
            Guard.dpm(c).removeActiveAdmin(Guard.admin(c))
        } catch (e: SecurityException) {
        }
    }

    fun problems(c: Context, v: org.json.JSONObject): List<String> {
        val out = mutableListOf<String>()
        if (released(c) || v.optBoolean("off", false)) return out
        if (!Shield.enabled(c)) out += "The site filter is off in Android's accessibility settings, so Paladin isn't blocking sites."
        if (!Protection.active(c)) out += "Uninstall protection is off, so Paladin can be uninstalled at once."
        return out
    }

    fun state(c: Context): Map<String, Any?> = mapOf(
        "shield" to Shield.enabled(c),
        "protection" to Protection.active(c),
        "released" to released(c),
    )
}
