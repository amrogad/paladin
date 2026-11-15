package com.amrogad.paladin

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        MethodChannel(engine.dartExecutor.binaryMessenger, "paladin").setMethodCallHandler { call, result ->
            val c = applicationContext
            when (call.method) {
                "status" -> result.success(Guard.status(c))
                "ask" -> {
                    val r = Guard.ask(c, call.arguments as String)
                    result.success(r.getLong("ready"))
                }
                "go" -> result.success(Guard.go(c, call.arguments as Int))
                "cancel" -> {
                    Guard.cancel(c, call.arguments as Int)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }
}
