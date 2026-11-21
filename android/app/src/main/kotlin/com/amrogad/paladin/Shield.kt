package com.amrogad.paladin

import android.accessibilityservice.AccessibilityService
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.provider.Settings
import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityNodeInfo
import android.widget.Toast

/**
 * Standard tier only: Android's accessibility service keeps Paladin from being switched off in a weak
 * moment. When a Settings screen that would turn off Paladin's filter, this service or its uninstall
 * protection opens while protection is on, it steps back and says how to do it properly (a request that
 * waits the time lock). It reads only the names on Settings screens, never other apps.
 */
class Shield : AccessibilityService() {
    private var lastBack = 0L

    override fun onAccessibilityEvent(e: AccessibilityEvent) {
        if (e.eventType != AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED && e.eventType != AccessibilityEvent.TYPE_WINDOW_CONTENT_CHANGED) return
        val pkg = e.packageName?.toString() ?: return
        if (pkg !in SETTINGS_APPS || Guard.owner(this) || Standard.released(this) || !Rules.protectionOn(this)) return
        val root = rootInActiveWindow ?: return
        val words = mutableListOf<String>()
        collect(root, words, 0)
        if (!dangerous(words)) return
        val now = System.currentTimeMillis()
        if (now - lastBack < 800) return
        lastBack = now
        performGlobalAction(GLOBAL_ACTION_BACK)
        Toast.makeText(this, "Switching Paladin off waits your time lock. Ask for it in Paladin.", Toast.LENGTH_LONG).show()
    }

    private fun collect(n: AccessibilityNodeInfo, out: MutableList<String>, depth: Int) {
        if (depth > 25 || out.size > 400) return
        n.text?.let { out += it.toString() }
        n.contentDescription?.let { out += it.toString() }
        for (i in 0 until n.childCount) n.getChild(i)?.let { collect(it, out, depth + 1) }
    }

    override fun onInterrupt() {}

    companion object {
        private val SETTINGS_APPS = setOf(
            "com.android.settings", "com.miui.securitycenter", "com.samsung.android.lool", "com.android.vpndialogs",
            "com.google.android.packageinstaller", "com.android.packageinstaller", "com.miui.packageinstaller",
        )
        private val OFF_WORDS = listOf(
            "disconnect", "forget vpn", "always-on vpn", "turn off", "uninstall", "force stop", "deactivate",
            "use paladin", "stop paladin", "clear storage", "clear data", "remove",
        )

        /** A screen about Paladin with a way to switch it off on it. */
        fun dangerous(words: List<String>): Boolean {
            val all = words.joinToString(" ").lowercase()
            return "paladin" in all && OFF_WORDS.any { it in all }
        }

        fun enabled(c: Context): Boolean {
            val list = Settings.Secure.getString(c.contentResolver, Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES) ?: return false
            return list.split(':').any { it.equals(ComponentName(c, Shield::class.java).flattenToString(), ignoreCase = true) }
        }

        fun openSettings(c: Context) = c.startActivity(Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
    }
}

/** On the Standard tier, Paladin as a device admin can't be uninstalled until it's deactivated first. */
object Protection {
    fun active(c: Context) = Guard.dpm(c).isAdminActive(Guard.admin(c))

    fun askIntent(c: Context): Intent = Intent(android.app.admin.DevicePolicyManager.ACTION_ADD_DEVICE_ADMIN)
        .putExtra(android.app.admin.DevicePolicyManager.EXTRA_DEVICE_ADMIN, Guard.admin(c))
        .putExtra(
            android.app.admin.DevicePolicyManager.EXTRA_ADD_EXPLANATION,
            "So Paladin can't be uninstalled in a weak moment. You can still remove it: ask in Paladin and it waits your time lock.",
        )
}
