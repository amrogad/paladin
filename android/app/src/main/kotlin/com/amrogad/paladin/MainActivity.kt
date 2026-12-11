package com.amrogad.paladin

import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    /** The answer to the Standard tier's uninstall protection screen, sent when Android's own screen closes. */
    private var waiting: io.flutter.plugin.common.MethodChannel.Result? = null

    @Deprecated("FlutterActivity still routes results through this")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: android.content.Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == ADMIN) {
            waiting?.success(resultCode == RESULT_OK)
            waiting = null
        }
    }

    companion object {
        private const val ADMIN = 42
        private const val ISSUES = "https://github.com/amrogad/paladin/issues/new/choose"
        /** Calls that can hide or show apps, which may take seconds: they run in order, off the main thread. */
        private val SLOW = setOf("allowList", "unlist", "change", "resume", "pause", "remove", "ask", "rule", "go", "cancel", "stopProtecting", "setBrowser", "checkDns", "bypassApps", "browsers")
        private val worker = java.util.concurrent.Executors.newSingleThreadExecutor()
    }

    /** Wi-Fi sync hears the other phones' broadcasts only with this lock. The guard holds its own; this one covers
     *  a parent's phone, which runs no guard, while Paladin is open. */
    private var multicast: android.net.wifi.WifiManager.MulticastLock? = null

    override fun onPause() {
        multicast?.release()
        super.onPause()
    }

    override fun onResume() {
        super.onResume()
        multicast = multicast ?: (applicationContext.getSystemService(WIFI_SERVICE) as android.net.wifi.WifiManager)
            .createMulticastLock("paladin-app").apply { setReferenceCounted(false) }
        multicast?.acquire()
        // Opening Paladin puts everything back in line, off the main thread.
        val c = applicationContext
        Thread {
            try {
                Guard.sweep(c)
            } catch (e: RuntimeException) {
                android.util.Log.w(Guard.TAG, "sweep on open", e)
            }
        }.start()
    }

    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        MethodChannel(engine.dartExecutor.binaryMessenger, "paladin").setMethodCallHandler { call, result ->
            val c = applicationContext
            val pin = call.argument<String>("pin")
            if (call.method in SLOW) {
                val main = android.os.Handler(android.os.Looper.getMainLooper())
                worker.execute {
                    val out = runCatching { slow(c, call, pin) }
                    main.post { out.fold({ result.success(it) }, { result.error("paladin", it.message ?: "Something went wrong.", null) }) }
                }
                return@setMethodCallHandler
            }
            try {
                when (call.method) {
                    "state" -> result.success(call.argument<String>("group")?.let { Rules.kidState(c, it) } ?: Rules.state(c))
                    "openShield" -> {
                        Shield.openSettings(this)
                        result.success(true)
                    }
                    // The Private DNS name the current network uses, for the Standard setup's check.
                    "dnsActive" -> result.success(Dns.active(c) ?: "")
                    // Apps can't open Android's Private DNS choice itself: the network settings hold it on most
                    // phones, and Settings' search finds it on the rest.
                    "openDnsSettings" -> result.success(
                        listOf(android.provider.Settings.ACTION_WIRELESS_SETTINGS, android.provider.Settings.ACTION_SETTINGS).any { action ->
                            try {
                                startActivity(Intent(action))
                                true
                            } catch (e: ActivityNotFoundException) {
                                false
                            }
                        },
                    )
                    // The issue forms on GitHub, in the browser. Nothing is sent from here.
                    "openIssues" -> {
                        try {
                            startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(ISSUES)).addCategory(Intent.CATEGORY_BROWSABLE))
                            result.success(true)
                        } catch (e: ActivityNotFoundException) {
                            result.success(false)
                        }
                    }
                    "allowProtection" -> {
                        if (Protection.active(c)) {
                            result.success(true)
                        } else {
                            waiting = result
                            @Suppress("DEPRECATION")
                            startActivityForResult(Protection.askIntent(c), ADMIN)
                        }
                    }
                    "apps" -> result.success(Guard.launchable(c))
                    "openDefaultApps" -> result.success(
                        try {
                            startActivity(Intent(android.provider.Settings.ACTION_MANAGE_DEFAULT_APPS_SETTINGS))
                            true
                        } catch (e: ActivityNotFoundException) {
                            false
                        },
                    )
                    "notes" -> result.success((Notes.list(c) ?: org.json.JSONArray()).toString())
                    "noteSeal" -> result.success(Notes.seal(c, call.argument<String>("title")!!, call.argument<String>("text")!!, call.argument<Int>("hours")!!))
                    "noteAsk" -> result.success(Notes.ask(c, call.argument<Int>("id")!!))
                    "noteClose" -> result.success(Notes.close(c, call.argument<Int>("id")!!))
                    "noteDelete" -> result.success(Notes.delete(c, call.argument<Int>("id")!!))
                    "noteText" -> result.success(Notes.text(c, call.argument<Int>("id")!!))
                    "copySecret" -> {
                        val clip = android.content.ClipData.newPlainText("Paladin note", call.argument<String>("text") ?: "")
                        clip.description.extras = android.os.PersistableBundle().apply { putBoolean("android.content.extra.IS_SENSITIVE", true) }
                        getSystemService(android.content.ClipboardManager::class.java).setPrimaryClip(clip)
                        result.success("ok")
                    }
                    // Locking a note again clears the copy it left, if it's still the one on the clipboard.
                    "clearSecret" -> {
                        val cm = getSystemService(android.content.ClipboardManager::class.java)
                        if (cm.primaryClipDescription?.label == "Paladin note") cm.clearPrimaryClip()
                        result.success("ok")
                    }
                    // While a note is on screen, screenshots and screen recording (adb's too) show nothing.
                    "secure" -> {
                        if (call.argument<Boolean>("on") == true) {
                            window.addFlags(android.view.WindowManager.LayoutParams.FLAG_SECURE)
                        } else {
                            window.clearFlags(android.view.WindowManager.LayoutParams.FLAG_SECURE)
                        }
                        result.success("ok")
                    }
                    // A child's phone pairs only with the parent PIN; other phones show a code at once, and the
                    // engine keeps two of the owner's own phones from sharing rules until that waited the lock.
                    "pairShow" -> result.success((if (Rules.load(c).mode == "child") Rules.pairGate(c, pin) else null) ?: Core.run(c, "pair"))
                    "pairOffers" -> result.success(
                        org.json.JSONObject().put("offers", runCatching { org.json.JSONArray(Core.run(c, "offers")) }.getOrDefault(org.json.JSONArray())).put("news", Core.pairNews(c) ?: org.json.JSONObject.NULL).toString(),
                    )
                    "pairAsk" -> result.success(Rules.askPairOwn(c, pin))
                    "rename" -> result.success(
                        if (Core.rename(c, call.argument<String>("id")!!, call.argument<String>("name") ?: "")) "Renamed." else "That phone isn't paired with this one any more.",
                    )
                    "kid" -> {
                        val group = call.argument<String>("group")!!
                        val action = call.argument<String>("action")!!
                        val value = call.argument<String>("value") ?: ""
                        // A pause or rule change may sync with the child's phone; that's network work, off the main thread.
                        val main = android.os.Handler(android.os.Looper.getMainLooper())
                        Thread {
                            val said = try {
                                Rules.kid(c, group, action, value)
                            } catch (e: RuntimeException) {
                                "That didn't work. Nothing was changed."
                            }
                            main.post { result.success(said) }
                        }.start()
                    }
                    "unmanage" -> result.success(if (Core.unmanage(c, call.argument<String>("group")!!)) "This phone no longer manages it. Its rules stay as they are." else "Already done.")
                    "useForMyself" -> result.success(Rules.useForMyself(c))
                    "pairJoin" -> {
                        val ip = call.argument<String>("ip")!!
                        val port = call.argument<Int>("port")!!
                        val code = call.argument<String>("code")!!.filter { it.isDigit() }
                        val blocked = if (Rules.load(c).mode == "child") Rules.pairGate(c, pin) else null
                        if (blocked != null) {
                            result.success(blocked)
                        } else {
                            // Network work can't run on the main thread; the answer goes back on it.
                            val main = android.os.Handler(android.os.Looper.getMainLooper())
                            Thread {
                                val said = Core.run(c, "join", "$ip $port $code")
                                try {
                                    Guard.apply(c)
                                } catch (e: RuntimeException) {
                                    android.util.Log.w(Guard.TAG, "apply after pairing", e)
                                }
                                main.post { result.success(said) }
                            }.start()
                        }
                    }
                    // Unpairing your own phones loosens nothing: each keeps the rules it has. A child's phone needs the PIN.
                    "unpair" -> result.success((if (Rules.load(c).mode == "child") Rules.pairGate(c, pin) else null) ?: Core.run(c, "unpair"))
                    "ruleLabel" -> {
                        Rules.saveRuleLabel(c, call.argument<String>("name")!!, call.argument<String>("label") ?: "")
                        result.success("ok")
                    }
                    "checkPin" -> result.success(if (Rules.pinOk(c, pin)) "ok" else "no")
                    "changePin" -> result.success(Rules.changePin(c, pin, call.argument<String>("newPin")))
                    "tourAtStart" -> {
                        Rules.setTourAtStart(c, call.argument<Boolean>("on") == true)
                        result.success("ok")
                    }
                    "finishSetup" -> {
                        val chosen = Rules(
                            mode = call.argument<String>("mode") ?: "self",
                            blockInstalls = call.argument<Boolean>("blockInstalls") ?: true,
                            dnsFilter = call.argument<Boolean>("dnsFilter") ?: true,
                            delayMinutes = call.argument<Int>("delayMinutes") ?: (24 * 60),
                            protectedApps = call.argument<List<String>>("protectedApps") ?: emptyList(),
                            dnsHost = call.argument<String>("dnsHost")?.trim()?.lowercase() ?: Dns.RECOMMENDED,
                        )
                        val allow = call.argument<List<String>>("allowApps") ?: emptyList()
                        val browser = call.argument<String>("browser")
                        // Setting up hides apps one by one, which can take longer than the screen may wait.
                        val main = android.os.Handler(android.os.Looper.getMainLooper())
                        Thread {
                            val said = try {
                                Rules.finishSetup(c, chosen, pin, allow, browser)
                            } catch (e: RuntimeException) {
                                android.util.Log.w(Guard.TAG, "finishing setup", e)
                                "Setting up didn't finish. Close Paladin and open it again."
                            }
                            main.post { result.success(said) }
                        }.start()
                    }
                    else -> result.notImplemented()
                }
            } catch (e: Exception) {
                result.error("paladin", e.message ?: "Something went wrong.", null)
            }
        }
    }

    private fun slow(c: android.content.Context, call: io.flutter.plugin.common.MethodCall, pin: String?): Any? = when (call.method) {
        "allowList" -> Rules.allowApp(c, call.argument<String>("pkg")!!, pin)
        "unlist" -> Guard.listRemove(c, call.argument<String>("pkg")!!)
        "setBrowser" -> Guard.setBrowser(c, call.argument<String>("pkg")!!)
        "checkDns" -> call.argument<String>("host")!!.trim().lowercase().let { if (it in Dns.SAFE) "ok" else Rules.dnsRefused(it) ?: "ok" }
        "bypassApps" -> if (Guard.owner(c)) Guard.bypassOnPhone(c) else emptyList()
        "browsers" -> if (Guard.owner(c)) Guard.browsers(c) else mapOf("apps" to emptyList<Any>(), "current" to null)
        "change" -> Rules.change(c, call.argument<String>("key")!!, call.argument<String>("value")!!, pin)
        "resume" -> Rules.resume(c)
        "pause" -> Rules.pause(c, pin)
        "remove" -> Rules.remove(c, pin)
        "ask" -> Rules.askApp(c, call.argument<String>("pkg")!!, pin)
        "rule" -> Rules.rule(c, call.argument<String>("name")!!, call.argument<String>("wait")!!, pin, call.argument<Boolean>("keep") == true)
        "go" -> Rules.go(c, call.argument<Any>("id").toString())
        "cancel" -> Rules.cancel(c, call.argument<Any>("id").toString())
        "stopProtecting" -> Rules.stopProtecting(c).also { Guard.apply(c) }
        else -> null
    }
}
