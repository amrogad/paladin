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
            .put("delay_hours", r.delayHours)
            .put("site_filter", r.dnsFilter)
            .put("time_zone", TimeZone.getDefault().id)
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
        ensureOpen(c)
        return call(cmd, arg, parentOk)
    }

    fun view(c: Context): JSONObject = JSONObject(run(c, "view"))
}
