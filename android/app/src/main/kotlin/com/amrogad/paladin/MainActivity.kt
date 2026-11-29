package com.amrogad.paladin

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    /** Answers for the Standard tier's permission screens, sent when Android's own screen closes. */
    private var waiting: io.flutter.plugin.common.MethodChannel.Result? = null

    @Deprecated("FlutterActivity still routes results through this")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: android.content.Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == VPN || requestCode == ADMIN) {
            if (requestCode == VPN && resultCode == RESULT_OK) Standard.apply(applicationContext)
            waiting?.success(resultCode == RESULT_OK)
            waiting = null
        }
    }

    companion object {
        private const val VPN = 41
        private const val ADMIN = 42
    }

    override fun onResume() {
        super.onResume()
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
            try {
                when (call.method) {
                    "state" -> result.success(Rules.state(c))
                    "allowFilter" -> {
                        val ask = Filter.consent(c)
                        if (ask == null) {
                            Standard.apply(c)
                            result.success(true)
                        } else {
                            waiting = result
                            @Suppress("DEPRECATION")
                            startActivityForResult(ask, VPN)
                        }
                    }
                    "openShield" -> {
                        Shield.openSettings(this)
                        result.success(true)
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
                    "trust" -> result.success(Guard.trust(c, call.argument<String>("pkg")!!))
                    "untrust" -> result.success(Guard.untrust(c, call.argument<String>("pkg")!!))
                    "change" -> result.success(Rules.change(c, call.argument<String>("key")!!, call.argument<String>("value")!!, pin))
                    "pass" -> result.success(Rules.startPass(c, pin))
                    "resume" -> result.success(Rules.resume(c))
                    "pause" -> result.success(Rules.pause(c, pin))
                    "remove" -> result.success(Rules.remove(c, pin))
                    "ask" -> result.success(Rules.askApp(c, call.argument<String>("pkg")!!, pin))
                    "rule" -> result.success(Rules.rule(c, call.argument<String>("name")!!, call.argument<String>("wait")!!, pin))
                    "keep" -> result.success(Rules.keep(c, call.argument<String>("name")!!, call.argument<Boolean>("on") == true, pin))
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
                    "go" -> result.success(Rules.go(c, call.argument<Any>("id").toString()))
                    "cancel" -> result.success(Rules.cancel(c, call.argument<Any>("id").toString()))
                    "pairShow" -> result.success(Rules.pairGate(c, pin) ?: Core.run(c, "pair"))
                    "pairOffers" -> result.success(Core.run(c, "offers"))
                    "pairJoin" -> {
                        val ip = call.argument<String>("ip")!!
                        val port = call.argument<Int>("port")!!
                        val code = call.argument<String>("code")!!.filter { it.isDigit() }
                        val blocked = Rules.pairGate(c, pin)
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
                    "unpair" -> result.success(Rules.pairGate(c, pin) ?: Core.run(c, "unpair"))
                    "finishSetup" -> {
                        val chosen = Rules(
                            mode = call.argument<String>("mode") ?: "self",
                            blockInstalls = call.argument<Boolean>("blockInstalls") ?: true,
                            dnsFilter = call.argument<Boolean>("dnsFilter") ?: true,
                            passesPerWeek = call.argument<Int>("passesPerWeek") ?: 4,
                            passMinutes = call.argument<Int>("passMinutes") ?: 120,
                            weekStart = call.argument<Int>("weekStart") ?: 24,
                            delayMinutes = call.argument<Int>("delayMinutes") ?: (24 * 60),
                            protectedApps = call.argument<List<String>>("protectedApps") ?: emptyList(),
                        )
                        result.success(Rules.finishSetup(c, chosen, pin))
                    }
                    else -> result.notImplemented()
                }
            } catch (e: Exception) {
                result.error("paladin", e.message ?: "Something went wrong.", null)
            }
        }
    }
}
