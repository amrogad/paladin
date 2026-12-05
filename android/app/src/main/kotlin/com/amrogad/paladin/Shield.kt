package com.amrogad.paladin

import android.accessibilityservice.AccessibilityService
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.content.res.Configuration
import android.graphics.Color
import android.graphics.PixelFormat
import android.graphics.Rect
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.provider.Settings
import android.util.Log
import android.util.TypedValue
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityNodeInfo
import android.view.accessibility.AccessibilityWindowInfo
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView
import android.widget.Toast

/**
 * Paladin's site filter, through Android's accessibility service. In browsers it reads only the address bar: an
 * adult site or search, or one of the person's own site or word rules, gets a blocked page over it, leaving the
 * address bar free so another address can be opened. On the Standard
 * tier it also steps back from a Settings screen that would switch Paladin off. Nothing it reads is kept.
 */
class Shield : AccessibilityService() {
    private var lastBack = 0L
    /** The address bar's id that worked in each browser. */
    private val bars = HashMap<String, String>()
    /** Whether each browser's address was blocked when it was last read, for when its bar is out of view. */
    private val blockedIn = HashMap<String, Boolean>()
    @Volatile private var browsers: Set<String> = emptySet()
    private var cover: View? = null
    private var coverIn: String? = null
    private var coverAt = Rect()
    private val main = Handler(Looper.getMainLooper())
    /** A safety net: the blocked page never stays over anything but the browser it covers. */
    private val stillThere = object : Runnable {
        override fun run() {
            if (cover == null) return
            val active = rootInActiveWindow?.packageName?.toString()
            if (active != null && active != coverIn && active !in KEEP_COVER) hideCover() else main.postDelayed(this, 1000)
        }
    }


    override fun onServiceConnected() {
        running = this
        watch()
        if (check.size == 0) {
            val c = applicationContext
            Thread { check = c.resources.openRawResource(R.raw.adult_sites).bufferedReader().useLines { SiteCheck(it) } }.start()
        }
    }

    override fun onUnbind(intent: Intent?): Boolean {
        hideCover()
        running = null
        return super.onUnbind(intent)
    }

    /** Events come only from Settings and the browsers on the phone, and from every app while a blocked page is
     *  up, so it goes the moment another app comes to the front. */
    private fun watch() {
        browsers = browsers(this)
        serviceInfo?.let {
            it.packageNames = if (cover != null) null else (SETTINGS_APPS + browsers).toTypedArray()
            serviceInfo = it
        }
    }

    override fun onAccessibilityEvent(e: AccessibilityEvent) {
        if (e.eventType == AccessibilityEvent.TYPE_WINDOWS_CHANGED) {
            // The keyboard came or went: the blocked page makes room for it.
            coverIn?.let { showCover(it, coverAt) }
            return
        }
        if (e.eventType != AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED && e.eventType != AccessibilityEvent.TYPE_WINDOW_CONTENT_CHANGED) return
        val pkg = e.packageName?.toString() ?: return
        when (pkg) {
            in SETTINGS_APPS -> guardSettings()
            in browsers -> checkAddress(pkg)
        }
        if (cover != null && pkg !in browsers) {
            val active = rootInActiveWindow?.packageName?.toString()
            if (active != null && active != coverIn && active !in KEEP_COVER) hideCover()
        }
    }

    private fun checkAddress(pkg: String) {
        val now = live(this)
        if (!now.on && now.sites.isEmpty() && now.words.isEmpty()) {
            hideCover()
            return
        }
        val root = rootInActiveWindow ?: return
        if (root.packageName?.toString() != pkg) return
        val bar = bar(root, pkg)
        if (bar == null) {
            // The bar is out of view (scrolled away, or a video full screen): the last answer for this browser stands.
            if (blockedIn[pkg] == true && cover == null) showCover(pkg, coverAt)
            return
        }
        // While the person types a new address, the answer stays as it was; the page they open is checked.
        if (bar.isFocused) {
            if (cover != null) showCover(pkg, Rect().also { bar.getBoundsInScreen(it) })
            return
        }
        val text = if (bar.isShowingHintText) null else bar.text?.toString()
        val blocked = text != null && check.blocks(text, now.filter, now.sites, now.words)
        blockedIn[pkg] = blocked
        if (!blocked) {
            hideCover()
            return
        }
        val at = Rect()
        bar.getBoundsInScreen(at)
        showCover(pkg, at)
    }

    /** The blocked page: over the page itself, leaving the browser's address bar free above or below it. */
    private fun showCover(pkg: String, bar: Rect) {
        val wm = getSystemService(WindowManager::class.java)
        val screen = wm.currentWindowMetrics.bounds
        val gap = dp(12)
        val lp = WindowManager.LayoutParams(
            WindowManager.LayoutParams.TYPE_ACCESSIBILITY_OVERLAY,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or
                WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS,
            PixelFormat.OPAQUE,
        )
        lp.gravity = Gravity.TOP or Gravity.START
        lp.width = screen.width()
        lp.fitInsetsTypes = 0
        // Never over the keyboard, so another address can be typed.
        val bottom = windows.firstOrNull { it.type == AccessibilityWindowInfo.TYPE_INPUT_METHOD }
            ?.let { Rect().also { r -> it.getBoundsInScreen(r) }.top } ?: screen.height()
        when {
            bar.isEmpty -> {
                lp.y = 0
                lp.height = bottom
            }
            bar.centerY() < screen.height() / 2 -> {
                lp.y = bar.bottom + gap
                lp.height = (bottom - lp.y).coerceAtLeast(0)
            }
            else -> {
                lp.y = 0
                lp.height = (bar.top - gap).coerceAtLeast(0)
            }
        }
        coverAt = Rect(bar)
        coverIn = pkg
        val view = cover
        if (view != null) {
            val was = view.layoutParams as WindowManager.LayoutParams
            if (was.y != lp.y || was.height != lp.height) wm.updateViewLayout(view, lp)
            return
        }
        val v = coverView()
        wm.addView(v, lp)
        cover = v
        Log.i(Guard.TAG, "page blocked in $pkg")
        watch()
        main.postDelayed(stillThere, 1000)
    }

    private fun hideCover() {
        val view = cover ?: return
        cover = null
        coverIn = null
        main.removeCallbacks(stillThere)
        Log.i(Guard.TAG, "blocked page gone")
        try {
            getSystemService(WindowManager::class.java).removeView(view)
        } catch (e: IllegalArgumentException) {
        }
        watch()
    }

    private fun coverView(): View {
        val night = (resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK) == Configuration.UI_MODE_NIGHT_YES
        val ink = Color.parseColor(if (night) "#E8ECF5" else "#141B2D")
        return LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setBackgroundColor(Color.parseColor(if (night) "#0E1320" else "#EFF4FC"))
            setPadding(dp(32), dp(32), dp(32), dp(32))
            addView(TextView(context).apply {
                setText(R.string.page_blocked)
                setTextColor(ink)
                setTextSize(TypedValue.COMPLEX_UNIT_SP, 22f)
                gravity = Gravity.CENTER
            })
            addView(TextView(context).apply {
                setText(R.string.block_hint)
                setTextColor(ink)
                alpha = 0.7f
                setTextSize(TypedValue.COMPLEX_UNIT_SP, 16f)
                gravity = Gravity.CENTER
                setPadding(0, dp(12), 0, dp(24))
            })
            addView(Button(context).apply {
                setText(R.string.block_back)
                setTextColor(Color.WHITE)
                isAllCaps = false
                setBackgroundColor(Color.parseColor("#2563EB"))
                setPadding(dp(28), dp(12), dp(28), dp(12))
                setOnClickListener { performGlobalAction(GLOBAL_ACTION_BACK) }
            })
        }
    }

    private fun dp(v: Int) = (v * resources.displayMetrics.density).toInt()

    private fun bar(root: AccessibilityNodeInfo, pkg: String): AccessibilityNodeInfo? {
        val known = bars[pkg]
        for (id in listOfNotNull(known) + BAR_IDS.filter { it != known }) {
            val n = root.findAccessibilityNodeInfosByViewId("$pkg:id/$id").firstOrNull() ?: continue
            bars[pkg] = id
            return n
        }
        return null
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
        /** Windows that can sit over a browser without the blocked page going: the status bar and notifications. */
        private val KEEP_COVER = setOf("com.android.systemui")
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
            running?.let { s -> s.main.post { s.watch() } }
        }

        private fun live(c: Context): Live {
            val now = SystemClock.uptimeMillis()
            live?.let { if (now - it.at < 30_000) return it }
            val on = !Standard.released(c) && Rules.protectionOn(c)
            // In a pause, the site and word rules kept through pauses still apply.
            val rules = if (on) Guard.customRules(c).keys else if (Standard.released(c)) emptySet() else Guard.keptRules(c).keys
            fun named(kind: String) = rules.filter { it.startsWith("$kind:") }.map { it.substringAfter(':') }.toSet()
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
