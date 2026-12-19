package com.treeal.palm_treeal_sdk

import android.content.Context
import android.os.Build
import com.tencent.palm.PalmManager
import id.treeal.palm.TreealPalmSdk
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class PalmSdkDiagnostics(private val context: Context) : MethodChannel.MethodCallHandler {
    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method != "getStatus") {
            result.notImplemented()
            return
        }
        try {
            val info = context.packageManager.getPackageInfo(context.packageName, 0)
            val code = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                info.longVersionCode
            } else {
                @Suppress("DEPRECATION")
                info.versionCode.toLong()
            }
            result.success(mapOf(
                "treeal" to libraryStatus(TreealPalmSdk::class.java.name),
                "tencent" to libraryStatus(PalmManager::class.java.name),
                "applicationVersion" to "${info.versionName}+$code",
            ))
        } catch (error: Exception) {
            result.error("diagnostics_unavailable", "Unable to inspect installed libraries", null)
        }
    }

    private fun libraryStatus(name: String): String = try {
        Class.forName(name, false, context.classLoader)
        "present"
    } catch (error: ClassNotFoundException) {
        "missing"
    } catch (error: LinkageError) {
        "incompatible"
    }
}
