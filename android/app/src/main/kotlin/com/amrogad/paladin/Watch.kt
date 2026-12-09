package com.amrogad.paladin

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.ServiceInfo
import android.database.ContentObserver
import android.os.Handler
import android.os.HandlerThread
import android.os.IBinder
import android.util.Log

/** Stays running so a new app is hidden the moment it lands, a browser installed again gets its settings back at
 *  once, and the DNS filter is checked every 30 seconds. */
class Watch : Service() {
    private val packages = object : BroadcastReceiver() {
        override fun onReceive(c: Context, i: Intent) {
            val pkg = i.data?.schemeSpecificPart ?: return
            if (i.action == Intent.ACTION_PACKAGE_FULLY_REMOVED) {
                Guard.forget(c, pkg)
            } else {
                Guard.check(c, pkg)
                Guard.pushPolicies(c)
            }
        }
    }
    private val ticker = HandlerThread("guard")
    private var multicast: android.net.wifi.WifiManager.MulticastLock? = null
    private lateinit var handler: Handler
    private var dnsWatch: ContentObserver? = null
    private val tick = object : Runnable {
        override fun run() {
            try {
                Rules.tick(this@Watch)
                Dns.tick(this@Watch)
                if (Guard.sweepDue(this@Watch)) Guard.sweep(this@Watch)
                passEndingSoon()
            } catch (e: RuntimeException) {
                Log.w(Guard.TAG, "guard tick", e)
            }
            handler.postDelayed(this, 30_000)
        }
    }

    override fun onCreate() {
        super.onCreate()
        Guard.watchStarted()
        val nm = getSystemService(NotificationManager::class.java)
        nm.createNotificationChannel(NotificationChannel("guard", getString(R.string.guard_channel), NotificationManager.IMPORTANCE_MIN))
        val n = Notification.Builder(this, "guard")
            .setSmallIcon(android.R.drawable.ic_lock_lock)
            .setContentTitle(getString(R.string.guard_on))
            .setContentIntent(Guard.openApp(this))
            .build()
        startForeground(1, n, ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE)
        val f = IntentFilter(Intent.ACTION_PACKAGE_ADDED).apply {
            addAction(Intent.ACTION_PACKAGE_REPLACED)
            addAction(Intent.ACTION_PACKAGE_FULLY_REMOVED)
            addAction(Intent.ACTION_PACKAGE_CHANGED)
            addDataScheme("package")
        }
        registerReceiver(packages, f, Context.RECEIVER_NOT_EXPORTED)
        // Wi-Fi sync listens for other devices' broadcasts; Android drops those without this lock.
        multicast = (applicationContext.getSystemService(Context.WIFI_SERVICE) as android.net.wifi.WifiManager)
            .createMulticastLock("paladin").apply {
                setReferenceCounted(false)
                acquire()
            }
        Core.ensureOpen(this)
        ticker.start()
        handler = Handler(ticker.looper)
        handler.post(tick)
        // Private DNS changed by anything else (adb included) goes back at once, not at the next tick.
        dnsWatch = object : ContentObserver(handler) {
            override fun onChange(selfChange: Boolean) {
                try {
                    Dns.force(this@Watch)
                } catch (e: RuntimeException) {
                    Log.w(Guard.TAG, "putting Private DNS back", e)
                }
            }
        }.also { o ->
            for (name in listOf("private_dns_mode", "private_dns_specifier")) {
                contentResolver.registerContentObserver(android.provider.Settings.Global.getUriFor(name), false, o)
            }
        }
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        Guard.apply(this)
        return START_STICKY
    }

    override fun onDestroy() {
        Guard.watchStopped()
        unregisterReceiver(packages)
        dnsWatch?.let { contentResolver.unregisterContentObserver(it) }
        multicast?.release()
        ticker.quitSafely()
        super.onDestroy()
    }

    /** One quiet heads-up five minutes before a pass ends, so it doesn't end mid-sentence. */
    private fun passEndingSoon() {
        val until = Core.view(this).optLong("passUntil", 0) * 1000
        val left = until - System.currentTimeMillis()
        val p = Guard.prefs(this)
        if (left <= 0 || left > 5 * 60_000 || p.getLong("told_pass_end", 0) == until) return
        p.edit().putLong("told_pass_end", until).apply()
        val nm = getSystemService(NotificationManager::class.java)
        nm.createNotificationChannel(NotificationChannel("pass", "Passes", NotificationManager.IMPORTANCE_DEFAULT))
        val n = Notification.Builder(this, "pass")
            .setSmallIcon(android.R.drawable.ic_lock_lock)
            .setContentTitle("Your pass ends in 5 minutes")
            .setContentText("Everything comes back on by itself.")
            .setContentIntent(Guard.openApp(this))
            .setAutoCancel(true)
            .build()
        try {
            nm.notify(3, n)
        } catch (e: SecurityException) {
        }
    }

    override fun onBind(intent: Intent?): IBinder? = null
}
