package com.amrogad.paladin

import android.accessibilityservice.AccessibilityService
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.SystemClock
import android.provider.Settings
import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityNodeInfo
import android.widget.Toast

/**
 * Paladin's site filter, through Android's accessibility service. In browsers it reads only the address bar: an
 * adult site or search, or one of the person's own site or word rules, sends the browser back. On the Standard
 * tier it also steps back from a Settings screen that would switch Paladin off. Nothing it reads is kept.
 */
class Shield : AccessibilityService() {
    private var lastBack = 0L
    private var lastLeave = 0L
    /** The address bar's id that worked in each browser. */
    private val bars = HashMap<String, String>()
    @Volatile private var browsers: Set<String> = emptySet()


    override fun onServiceConnected() {
        running = this
        watch()
        if (check.size == 0) {
            val c = applicationContext
            Thread { check = c.resources.openRawResource(R.raw.adult_sites).bufferedReader().useLines { SiteCheck(it) } }.start()
        }
    }

    override fun onUnbind(intent: Intent?): Boolean {
        running = null
        return super.onUnbind(intent)
    }

    /** Events come only from Settings and the browsers on the phone. */
    private fun watch() {
        browsers = browsers(this)
        serviceInfo?.let {
            it.packageNames = (SETTINGS_APPS + browsers).toTypedArray()
            serviceInfo = it
        }
    }

    override fun onAccessibilityEvent(e: AccessibilityEvent) {
        if (e.eventType != AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED && e.eventType != AccessibilityEvent.TYPE_WINDOW_CONTENT_CHANGED) return
        when (val pkg = e.packageName?.toString() ?: return) {
            in SETTINGS_APPS -> guardSettings()
            in browsers -> checkAddress(pkg)
        }
    }

    private fun checkAddress(pkg: String) {
        val now = live(this)
        if (!now.on) return
        val root = rootInActiveWindow ?: return
        if (root.packageName?.toString() != pkg) return
        val bar = bar(root, pkg) ?: return
        // While the person types, nothing is checked; the page they open is.
        if (bar.isFocused || bar.isShowingHintText) return
        val text = bar.text?.toString() ?: return
        if (check.blocks(text, now.filter, now.sites, now.words)) leave()
    }

    private fun bar(root: AccessibilityNodeInfo, pkg: String): AccessibilityNodeInfo? {
        val known = bars[pkg]
        for (id in listOfNotNull(known) + BAR_IDS.filter { it != known }) {
            val n = root.findAccessibilityNodeInfosByViewId("$pkg:id/$id").firstOrNull() ?: continue
            bars[pkg] = id
            return n
        }
        return null
    }

    /** Back from the page. If it's still there a moment later (a new tab has nothing to go back to), home. */
    private fun leave() {
        val now = SystemClock.uptimeMillis()
        if (now - lastLeave < 800) return
        val again = now - lastLeave < 4000
        lastLeave = now
        performGlobalAction(if (again) GLOBAL_ACTION_HOME else GLOBAL_ACTION_BACK)
        Toast.makeText(this, R.string.page_blocked, Toast.LENGTH_SHORT).show()
    }

    /** Standard tier only: a Settings screen that would switch Paladin off steps back to where it was. */
    private fun guardSettings() {
        if (Guard.owner(this) || Standard.released(this) || !Rules.protectionOn(this)) return
        // Android's screen for turning uninstall protection on also offers Uninstall: Paladin just opened it, so let
        // it through until protection is on.
        if (!Protection.active(this) && SystemClock.uptimeMillis() - Protection.askedAt < 120_000) return
        val root = rootInActiveWindow ?: return
        val words = mutableListOf<String>()
        collect(root, words, 0)
        if (!dangerous(words)) return
        val now = System.currentTimeMillis()
        if (now - lastBack < 800) return
        lastBack = now
        performGlobalAction(GLOBAL_ACTION_BACK)
        Toast.makeText(this, if (Rules.load(this).mode == "child") R.string.settings_blocked_child else R.string.settings_blocked, Toast.LENGTH_LONG).show()
    }

    private fun collect(n: AccessibilityNodeInfo, out: MutableList<String>, depth: Int) {
        if (depth > 25 || out.size > 400) return
        n.text?.let { out += it.toString() }
        n.contentDescription?.let { out += it.toString() }
        for (i in 0 until n.childCount) n.getChild(i)?.let { collect(it, out, depth + 1) }
    }

    override fun onInterrupt() {}

    /** What the check needs from the rules: read again at most every 30 seconds, or at once after a change. */
    private class Live(val on: Boolean, val filter: Boolean, val sites: Set<String>, val words: Set<String>, val at: Long)

    companion object {
        private val SETTINGS_APPS = setOf(
            "com.android.settings", "com.miui.securitycenter", "com.samsung.android.lool",
            "com.google.android.packageinstaller", "com.android.packageinstaller", "com.miui.packageinstaller",
        )
        private val OFF_WORDS = listOf(
            "turn off", "uninstall", "force stop", "deactivate", "use paladin", "stop paladin", "clear storage", "clear data", "remove",
        )
        /** Address bars by their id: Chrome and the browsers built on it, Samsung Internet, Firefox, Opera,
         *  DuckDuckGo and Yandex. */
        private val BAR_IDS = listOf(
            "url_bar", "location_bar_edit_text", "mozac_browser_toolbar_url_view", "url_field", "omnibarTextInput",
            "bro_omnibar_address_title_text",
        )

        @Volatile private var check = SiteCheck()
        @Volatile private var live: Live? = null
        @Volatile private var running: Shield? = null

        /** The rules or the apps changed: read the rules again, and watch any new browser. */
        fun changed() {
            live = null
            running?.watch()
        }

        private fun live(c: Context): Live {
            val now = SystemClock.uptimeMillis()
            live?.let { if (now - it.at < 30_000) return it }
            val rules = Guard.customRules(c).keys
            fun named(kind: String) = rules.filter { it.startsWith("$kind:") }.map { it.substringAfter(':') }.toSet()
            val on = !Standard.released(c) && Rules.protectionOn(c)
            return Live(on, on && Rules.siteFilterOn(c), named("site"), named("word"), now).also { live = it }
        }

        /** Every app that opens web links: the browsers, whose address bars the filter reads. */
        fun browsers(c: Context): Set<String> {
            val web = Intent(Intent.ACTION_VIEW, Uri.parse("https://example.com")).addCategory(Intent.CATEGORY_BROWSABLE)
            return c.packageManager.queryIntentActivities(web, PackageManager.MATCH_ALL).map { it.activityInfo.packageName }.toSet() - c.packageName
        }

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

    /** When Paladin last opened Android's screen for turning protection on, in uptime milliseconds. */
    @Volatile var askedAt = -1_000_000L

    fun askIntent(c: Context): Intent {
        askedAt = SystemClock.uptimeMillis()
        return Intent(android.app.admin.DevicePolicyManager.ACTION_ADD_DEVICE_ADMIN)
            .putExtra(android.app.admin.DevicePolicyManager.EXTRA_DEVICE_ADMIN, Guard.admin(c))
            .putExtra(android.app.admin.DevicePolicyManager.EXTRA_ADD_EXPLANATION, c.getString(R.string.admin_explain))
    }
}
