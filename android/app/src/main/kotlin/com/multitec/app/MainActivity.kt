package com.multitec.app

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Opens an installed app by its package (M-14: Gmail does not claim
        // mail.google.com links, so "Correo" would open the browser). Answers
        // false when the app is not there; the Dart side then opens the web.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.multitec.app/apps")
            .setMethodCallHandler { call, result ->
                if (call.method != "openApp") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val pkg = call.argument<String>("package")
                val intent = pkg?.let { packageManager.getLaunchIntentForPackage(it) }
                if (intent == null) {
                    result.success(false)
                    return@setMethodCallHandler
                }
                try {
                    startActivity(intent)
                    result.success(true)
                } catch (e: Exception) {
                    result.success(false)
                }
            }
    }
}
