package com.treeal.palm_treeal_sdk

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import androidx.core.view.WindowCompat
import androidx.core.view.WindowInsetsCompat
import androidx.core.view.WindowInsetsControllerCompat

class MainActivity : FlutterActivity() {
    private var palmBridge: PalmSdkBridge? = null
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        palmBridge = PalmSdkBridge(applicationContext,
            MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "id.treeal.palm/sdk"))
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "id.treeal.palm/diagnostics")
            .setMethodCallHandler(PalmSdkDiagnostics(applicationContext))
    }

    override fun onStop() {
        palmBridge?.close()
        super.onStop()
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        palmBridge?.dispose()
        palmBridge = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun onWindowFocusChanged(hasFocus: Boolean) {
        super.onWindowFocusChanged(hasFocus)
        if (hasFocus) {
            WindowCompat.getInsetsController(window, window.decorView).apply {
                systemBarsBehavior =
                    WindowInsetsControllerCompat.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE
                hide(WindowInsetsCompat.Type.systemBars())
            }
        }
    }
}
