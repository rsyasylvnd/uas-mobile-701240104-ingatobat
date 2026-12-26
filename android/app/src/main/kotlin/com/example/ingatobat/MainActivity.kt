package com.example.ingatobat

import android.app.KeyguardManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "ingatobat/layar")
            .setMethodCallHandler { call, result ->
                if (call.method == "tutupJikaTerkunci") {
                    val kunci = getSystemService(KeyguardManager::class.java)
                    if (kunci.isKeyguardLocked) moveTaskToBack(true)
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
    }
}