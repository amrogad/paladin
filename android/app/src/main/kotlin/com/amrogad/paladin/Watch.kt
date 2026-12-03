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
import android.os.Handler
import android.os.HandlerThread
import android.os.IBinder
import android.util.Log

/** Stays running so a new app is hidden the moment it lands, and keeps the DNS filter answering. */
class Watch : Service() {
    private val packages = object : BroadcastReceiver() {
        override fun onReceive(c: Context, i: Intent) {
            val pkg = i.data?.schemeSpecificPart ?: return
            if (i.action == Intent.ACTION_PACKAGE_FULLY_REMOVED) {
                Guard.forget(c, pkg)
            } else {
                Guard.reconfigure(c, pkg)
                Guard.check(c, pkg)
            }
            // A new browser gets its address bar checked from the start.
            Shield.changed()
        }
    }
    private val ticker = HandlerThread("dns")
    private var multicast: android.net.wifi.WifiManager.MulticastLock? = null
    private lateinit var handler: Handler
    private val tick = object : Runnable {
        override fun run() {
            try {
                Rules.tick(this@Watch)
                Guard.dnsTick(this@Watch)
                if (Guard.sweepDue(this@Watch)) Guard.sweep(this@Watch)
                passEndingSoon()
            } catch (e: RuntimeException) {
                Log.w(Guard.TAG, "dns tick", e)
            }
            handler.postDelayed(this, 30_000)
        }
    }

    override fun onCreate() {
        super.onCreate()
        Guard.watchStarted()
        val nm = getSystemService(NotificationManager::class.java)
        nm.createNotificationChannel(NotificationChannel("guard", "Guard", NotificationManager.IMPORTANCE_MIN))
        val n = Notification.Builder(this, "guard")
            .setSmallIcon(android.R.drawable.ic_lock_lock)
            .setContentTitle("Paladin is on")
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
        // A new network (Wi-Fi to mobile data, a pass that ended offline) gets the DNS filter checked at once.
        getSystemService(android.net.ConnectivityManager::class.java).registerDefaultNetworkCallback(network, handler)
    }

    private val network = object : android.net.ConnectivityManager.NetworkCallback() {
        override fun onAvailable(n: android.net.Network) {
            try {
                Guard.dnsTick(this@Watch)
            } catch (e: RuntimeException) {
                Log.w(Guard.TAG, "dns on network change", e)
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
        try {
            getSystemService(android.net.ConnectivityManager::class.java).unregisterNetworkCallback(network)
        } catch (e: IllegalArgumentException) {
        }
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
            .setAutoCancel(true)
            .build()
        try {
            nm.notify(3, n)
        } catch (e: SecurityException) {
        }
    }

    override fun onBind(intent: Intent?): IBinder? = null
}
