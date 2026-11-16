package com.amrogad.paladin

import android.app.admin.DeviceAdminReceiver
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/** The device-owner component. Its class name must never change, or the phone loses device owner. */
class Admin : DeviceAdminReceiver() {
    override fun onEnabled(c: Context, i: Intent) = Guard.setup(c)
}

class Boot : BroadcastReceiver() {
    override fun onReceive(c: Context, i: Intent) = Guard.setup(c)
}

/** Commands over adb only (the receiver needs the DUMP permission, which apps can't hold). */
class Control : BroadcastReceiver() {
    override fun onReceive(c: Context, i: Intent) {
        val cmd = i.getStringExtra("cmd")
        val pkg = i.getStringExtra("pkg")
        val host = i.getStringExtra("host")
        val out = when {
            cmd == "allow" && pkg != null -> Guard.allow(c, pkg)
            cmd == "disallow" && pkg != null -> Guard.disallow(c, pkg)
            cmd == "swap" && pkg != null && i.getStringExtra("old") != null ->
                Rules.swapProtected(c, pkg, i.getStringExtra("old")!!)
            cmd == "dns" && host != null -> {
                val pr = goAsync()
                Thread {
                    val r = Guard.dpm(c).setGlobalPrivateDnsModeSpecifiedHost(Guard.admin(c), host)
                    pr.resultData = "dns $host result $r"
                    pr.finish()
                }.start()
                return
            }
            cmd == "setup" -> {
                Guard.setup(c)
                Guard.statusText(c)
            }
            else -> Guard.statusText(c)
        }
        resultData = out
    }
}
