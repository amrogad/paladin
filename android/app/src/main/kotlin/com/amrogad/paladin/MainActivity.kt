package com.amrogad.paladin

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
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
                    "apps" -> result.success(Guard.launchable(c))
                    "change" -> result.success(Rules.change(c, call.argument<String>("key")!!, call.argument<String>("value")!!, pin))
                    "pass" -> result.success(Rules.startPass(c, pin))
                    "resume" -> result.success(Rules.resume(c))
                    "pause" -> result.success(Rules.pause(c, pin))
                    "remove" -> result.success(Rules.remove(c, pin))
                    "ask" -> result.success(Rules.askApp(c, call.argument<String>("pkg")!!, pin))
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
                            result.success(Core.run(c, "join", "$ip $port $code"))
                            Guard.apply(c)
                        }
                    }
                    "unpair" -> result.success(Rules.pairGate(c, pin) ?: Core.run(c, "unpair"))
                    "finishSetup" -> {
                        val chosen = Rules(
                            mode = call.argument<String>("mode") ?: "self",
                            blockInstalls = call.argument<Boolean>("blockInstalls") ?: true,
                            dnsFilter = call.argument<Boolean>("dnsFilter") ?: true,
                            passesPerWeek = call.argument<Int>("passesPerWeek") ?: 4,
                            passMinutes = call.argument<Int>("passMinutes") ?: 60,
                            delayHours = call.argument<Int>("delayHours") ?: 24,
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
