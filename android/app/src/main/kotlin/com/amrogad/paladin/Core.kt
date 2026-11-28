package com.amrogad.paladin

import android.content.Context
import android.os.Build
import org.json.JSONObject
import java.util.TimeZone

/** The Rust core: the rules shared with paired devices (passes, time lock, pause) and Wi-Fi sync. */
object Core {
    init {
        System.loadLibrary("paladin_core")
    }

    @JvmStatic private external fun open(dir: String, name: String, defaults: String): String
    @JvmStatic external fun changed(): Boolean
    @JvmStatic private external fun call(cmd: String, arg: String, parentOk: Boolean): String

    @Volatile private var opened = false

    /** Opens the core once per process. A brand-new store starts from this phone's current rules. */
    @Synchronized
    fun ensureOpen(c: Context) {
        if (opened) return
        val r = Rules.load(c)
        val p = Guard.prefs(c)
        val defaults = JSONObject()
            .put("passes_per_week", r.passesPerWeek)
            .put("pass_minutes", r.passMinutes)
            .put("delay_minutes", r.delayMinutes)
            .put("site_filter", r.dnsFilter)
            .put("time_zone", TimeZone.getDefault().id)
            // A new phone's week starts Monday 00:00 in its own zone; an existing group keeps its own.
            .put("week_day", r.weekStart / 24)
            .put("week_hour", r.weekStart % 24)
        val name = "${Build.MANUFACTURER} ${Build.MODEL}".trim()
        val result = open(c.filesDir.resolve("shared").absolutePath, name, defaults.toString())
        opened = !result.startsWith("error")
        if (result == "new") {
            // Bring a pass that was running before the update along.
            call("import-pass", (p.getLong("pass_until", 0) / 1000).toString(), true)
            if (p.getBoolean("paused", false)) call("pause", "", true)
        }
    }

    fun run(c: Context, cmd: String, arg: String = "", parentOk: Boolean = false): String {
        return try {
            ensureOpen(c)
            call(cmd, arg, parentOk)
        } catch (e: Throwable) {
            "Paladin's shared rules didn't answer. Nothing was changed."
        }
    }

    /** The shared rules. If the core can't answer, protection counts as on with the phone's own settings,
     *  so a broken store never switches anything off or crashes the guard. */
    fun view(c: Context): JSONObject = try {
        JSONObject(run(c, "view"))
    } catch (e: Throwable) {
        val r = Rules.load(c)
        JSONObject()
            .put("settings", JSONObject().put("passes_per_week", r.passesPerWeek).put("pass_minutes", r.passMinutes)
                .put("delay_minutes", maxOf(r.delayMinutes, 24 * 60)).put("site_filter", true))
            .put("passesLeft", 0).put("passUntil", 0).put("paused", false).put("off", false)
            .put("paired", false).put("peers", 0).put("devices", org.json.JSONArray()).put("requests", org.json.JSONArray())
            .put("broken", true)
    }

    fun broken(c: Context): Boolean = view(c).optBoolean("broken", false)
}
