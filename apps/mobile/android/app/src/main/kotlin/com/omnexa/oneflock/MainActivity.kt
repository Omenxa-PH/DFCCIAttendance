package com.omnexa.oneflock

import android.content.ActivityNotFoundException
import android.content.Intent
import android.content.pm.ApplicationInfo
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val rehearsalChannel = "com.omnexa.oneflock/private_rehearsal"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, rehearsalChannel)
            .setMethodCallHandler { call, result ->
                if (call.method != "open") {
                    result.notImplemented()
                } else if ((applicationInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE) == 0 ||
                    packageName != "com.omnexa.oneflock.rehearsal"
                ) {
                    result.success(false)
                } else {
                    val activity = if (assets.list("")?.contains("auraface.onnx") == true) {
                        "OpenFaceSessionActivity"
                    } else {
                        "FaceSessionActivity"
                    }
                    val intent = Intent().setClassName(
                        packageName,
                        "com.omnexa.oneflock.phase05android.$activity",
                    )
                    try {
                        startActivity(intent)
                        result.success(true)
                    } catch (_: ActivityNotFoundException) {
                        result.success(false)
                    }
                }
            }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, rehearsalChannel)
            .setMethodCallHandler(null)
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
