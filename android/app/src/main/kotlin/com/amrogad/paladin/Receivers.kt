package com.amrogad.paladin

import android.app.admin.DeviceAdminReceiver
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/** The device-owner component. Its class name must never change, or the phone loses device owner. */
class Admin : DeviceAdminReceiver() {
    override fun onEnabled(c: Context, i: Intent) = Guard.setup(c)

    /** Standard tier: shown when someone tries to deactivate Paladin in Settings. */
    override fun onDisableRequested(c: Context, i: Intent): CharSequence =
        when {
            Standard.released(c) -> c.getString(R.string.admin_released)
            Rules.load(c).mode == "child" -> c.getString(R.string.admin_waits_child)
            else -> c.getString(R.string.admin_waits)
        }
}

class Boot : BroadcastReceiver() {
    override fun onReceive(c: Context, i: Intent) = Guard.setup(c)
}

/** Every 15 minutes: the guard comes back if it was killed, and everything is put back in line, so a pass
 *  can't stay on because the guard died. */
class Tick : BroadcastReceiver() {
    override fun onReceive(c: Context, i: Intent) {
        // Standard: the guard comes back if it was killed.
        if (!Guard.owner(c)) {
            Guard.setup(c)
            return
        }
        try {
            c.startForegroundService(Intent(c, Watch::class.java))
        } catch (e: RuntimeException) {
            android.util.Log.w(Guard.TAG, "starting the guard", e)
        }
        Rules.tick(c)
        Guard.sweep(c)
    }

    companion object {
        private fun intent(c: Context) = android.app.PendingIntent.getBroadcast(
            c, 0, Intent(c, Tick::class.java), android.app.PendingIntent.FLAG_IMMUTABLE or android.app.PendingIntent.FLAG_UPDATE_CURRENT,
        )

        fun schedule(c: Context) {
            val am = c.getSystemService(android.app.AlarmManager::class.java)
            val every = android.app.AlarmManager.INTERVAL_FIFTEEN_MINUTES
            am.setInexactRepeating(android.app.AlarmManager.ELAPSED_REALTIME_WAKEUP, android.os.SystemClock.elapsedRealtime() + every, every, intent(c))
        }

        fun cancel(c: Context) = c.getSystemService(android.app.AlarmManager::class.java).cancel(intent(c))
    }
}

/** Commands over adb only (the receiver needs the DUMP permission, which apps can't hold). USB debugging stays
 *  on for development, so anything on the PC can send these: stricter ones apply at once,
 *  looser ones wait the time lock exactly like a tap in the app. */
class Control : BroadcastReceiver() {
    override fun onReceive(c: Context, i: Intent) {
        val cmd = i.getStringExtra("cmd")
        val pkg = i.getStringExtra("pkg")
        val out = when {
            cmd == "allow" && pkg != null -> Rules.askApp(c, pkg, null)
            cmd == "approve" && pkg != null && i.getStringExtra("key") != null ->
                Rules.approve(c, pkg, i.getStringExtra("key")!!, i.getBooleanExtra("list", false))
            cmd == "list" && pkg != null -> Rules.allowApp(c, pkg, null)
            cmd == "disallow" && pkg != null -> Guard.disallow(c, pkg)
            cmd == "rule" && i.getStringExtra("name") != null && i.getStringExtra("wait") != null ->
                Rules.rule(c, i.getStringExtra("name")!!, i.getStringExtra("wait")!!, null)
            cmd == "swap" && pkg != null && i.getStringExtra("old") != null ->
                Rules.swapProtected(c, pkg, i.getStringExtra("old")!!)
            cmd == "dns" && i.getStringExtra("host") != null -> Rules.change(c, "dnsHost", i.getStringExtra("host")!!, null)
            cmd == "setup" -> {
                Guard.setup(c)
                Guard.statusText(c)
            }
            else -> Guard.statusText(c)
        }
        resultData = out
    }
}
