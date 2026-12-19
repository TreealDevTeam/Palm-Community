package com.treeal.treeal_palm_estacionamento

import android.content.Context
import android.os.Build
import android.view.View
import android.view.WindowInsets
import android.view.WindowInsetsController
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMethodCodec

class MainActivity : FlutterActivity() {
    private var palmBridge: PalmSdkBridge? = null

    override fun onResume() {
        super.onResume()
        hideSystemBars()
    }

    override fun onWindowFocusChanged(hasFocus: Boolean) {
        super.onWindowFocusChanged(hasFocus)
        if (hasFocus) hideSystemBars()
    }

    @Suppress("DEPRECATION")
    private fun hideSystemBars() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            window.insetsController?.let { controller ->
                controller.systemBarsBehavior =
                    WindowInsetsController.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE
                controller.hide(WindowInsets.Type.systemBars())
            }
        } else {
            window.decorView.systemUiVisibility =
                View.SYSTEM_UI_FLAG_FULLSCREEN or
                    View.SYSTEM_UI_FLAG_HIDE_NAVIGATION or
                    View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY or
                    View.SYSTEM_UI_FLAG_LAYOUT_STABLE
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val plates = getSharedPreferences("vehicle_plates", Context.MODE_PRIVATE)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        palmBridge = PalmSdkBridge(applicationContext, MethodChannel(messenger, "id.treeal.palm/sdk"))
        MethodChannel(
            messenger,
            "com.treeal.parking/vehicle_plates",
            StandardMethodCodec.INSTANCE,
            messenger.makeBackgroundTaskQueue()
        ).setMethodCallHandler { call, result ->
            val userId = call.argument<String>("userId")
            if (userId.isNullOrBlank()) {
                result.error("invalid_user", "Identificador de usuário obrigatório.", null)
                return@setMethodCallHandler
            }

            when (call.method) {
                "find" -> result.success(plates.getString(userId, null))
                "findProfile" -> {
                    val plate = plates.getString(userId, null)
                    result.success(plate?.let {
                        mapOf("plate" to it, "name" to plates.getString("name:$userId", null))
                    })
                }
                "saveProfile" -> {
                    val name = call.argument<String>("name")
                    val plate = call.argument<String>("plate")
                    if (name.isNullOrBlank() || plate.isNullOrBlank()) {
                        result.error("invalid_profile", "Nome e placa obrigatórios.", null)
                    } else if (plates.edit().putString(userId, plate)
                            .putString("name:$userId", name).commit()) {
                        result.success(null)
                    } else {
                        result.error("write_failed", "Falha ao gravar o cadastro.", null)
                    }
                }
                "save" -> {
                    val plate = call.argument<String>("plate")
                    if (plate.isNullOrBlank()) {
                        result.error("invalid_plate", "Placa obrigatória.", null)
                    } else if (plates.edit().putString(userId, plate).commit()) {
                        result.success(null)
                    } else {
                        result.error("write_failed", "Falha ao gravar a placa.", null)
                    }
                }
                else -> result.notImplemented()
            }
        }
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
}
