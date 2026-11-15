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
            i.data?.schemeSpecificPart?.let { Guard.check(c, it) }
        }
    }
    private val ticker = HandlerThread("dns")
    private lateinit var handler: Handler
    private val tick = object : Runnable {
        override fun run() {
            try {
                Rules.tick(this@Watch)
                Guard.dnsTick(this@Watch)
            } catch (e: RuntimeException) {
                Log.w(Guard.TAG, "dns tick", e)
            }
            handler.postDelayed(this, 30_000)
        }
    }

    override fun onCreate() {
        super.onCreate()
        val nm = getSystemService(NotificationManager::class.java)
        nm.createNotificationChannel(NotificationChannel("guard", "Guard", NotificationManager.IMPORTANCE_MIN))
        val n = Notification.Builder(this, "guard")
            .setSmallIcon(android.R.drawable.ic_lock_lock)
            .setContentTitle("Paladin is on")
            .build()
        startForeground(1, n, ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE)
        val f = IntentFilter(Intent.ACTION_PACKAGE_ADDED).apply {
            addAction(Intent.ACTION_PACKAGE_REPLACED)
            addDataScheme("package")
        }
        registerReceiver(packages, f, Context.RECEIVER_NOT_EXPORTED)
        ticker.start()
        handler = Handler(ticker.looper)
        handler.post(tick)
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        Guard.apply(this)
        return START_STICKY
    }

    override fun onDestroy() {
        unregisterReceiver(packages)
        ticker.quitSafely()
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null
}
