package com.amrogad.paladin

import android.accessibilityservice.AccessibilityService
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.SystemClock
import android.provider.Settings
import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityNodeInfo
import android.widget.Toast

/**
 * The Standard tier's guard, through Android's accessibility service. It reads only Settings screens: one that
 * would switch Paladin off, or Android's Private DNS choice once it's set to Paladin's filter, gets a step back.
 * Nothing it reads is kept. On Strong it does nothing: device owner locks those settings instead.
 */
class Shield : AccessibilityService() {
    private var lastBack = 0L

    override fun onAccessibilityEvent(e: AccessibilityEvent) {
        if (e.eventType != AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED && e.eventType != AccessibilityEvent.TYPE_WINDOW_CONTENT_CHANGED) return
        if (e.packageName?.toString() in SETTINGS_APPS) guardSettings()
    }

    private fun guardSettings() {
        if (Guard.owner(this) || Standard.released(this) || !Rules.protectionOn(this)) return
        // Android's screen for turning uninstall protection on also offers Uninstall: Paladin just opened it, so let
        // it through until protection is on.
        if (!Protection.active(this) && SystemClock.uptimeMillis() - Protection.askedAt < 120_000) return
        val root = rootInActiveWindow ?: return
        val words = mutableListOf<String>()
        collect(root, words, 0)
        val message = when {
            dangerous(words) -> if (Rules.load(this).mode == "child") R.string.settings_blocked_child else R.string.settings_blocked
            Dns.wanted(this) != null && Dns.matches(this) && privateDnsChoice(words) -> R.string.dns_locked
            else -> return
        }
        val now = System.currentTimeMillis()
        if (now - lastBack < 800) return
        lastBack = now
        performGlobalAction(GLOBAL_ACTION_BACK)
        Toast.makeText(this, message, Toast.LENGTH_LONG).show()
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
            "com.android.settings", "com.miui.securitycenter", "com.samsung.android.lool",
            "com.google.android.packageinstaller", "com.android.packageinstaller", "com.miui.packageinstaller",
        )
        private val OFF_WORDS = listOf(
            "turn off", "uninstall", "force stop", "deactivate", "use paladin", "stop paladin", "clear storage", "clear data", "remove",
        )

        /** A screen about Paladin with a way to switch it off on it. */
        fun dangerous(words: List<String>): Boolean {
            val all = words.joinToString(" ").lowercase()
            return "paladin" in all && OFF_WORDS.any { it in all }
        }

        /** Android's Private DNS choice itself (Off, Automatic, a provider's name), not the row that opens it. */
        fun privateDnsChoice(words: List<String>): Boolean {
            val all = words.map { it.trim().lowercase() }
            return all.any { "private dns" in it } && "off" in all && "automatic" in all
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

    /** When Paladin last opened Android's screen for turning protection on, in uptime milliseconds. */
    @Volatile var askedAt = -1_000_000L

    fun askIntent(c: Context): Intent {
        askedAt = SystemClock.uptimeMillis()
        return Intent(android.app.admin.DevicePolicyManager.ACTION_ADD_DEVICE_ADMIN)
            .putExtra(android.app.admin.DevicePolicyManager.EXTRA_DEVICE_ADMIN, Guard.admin(c))
            .putExtra(android.app.admin.DevicePolicyManager.EXTRA_ADD_EXPLANATION, c.getString(R.string.admin_explain))
    }
}
