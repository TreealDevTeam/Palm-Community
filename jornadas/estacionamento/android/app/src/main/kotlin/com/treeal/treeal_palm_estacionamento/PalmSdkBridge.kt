package com.treeal.treeal_palm_estacionamento

import android.content.Context
import id.treeal.palm.TreealPalmSdk
import id.treeal.palm.api.*
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class PalmSdkBridge(private val context: Context, private val channel: MethodChannel) :
    MethodChannel.MethodCallHandler {
    private var sdk: TreealPalmSdk? = null
    private var pending: MethodChannel.Result? = null
    private var generation = 0

    init { channel.setMethodCallHandler(this) }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method == "cancel") {
            close()
            result.success(null)
            return
        }
        if (call.method !in setOf("readPalm", "enrollByTerminal", "enrollByQrCode", "readQrCode", "getModuleInfo")) {
            result.notImplemented()
            return
        }
        if (pending != null) {
            result.error("OPERATION_IN_PROGRESS", null, null)
            return
        }
        val key = call.argument<String>("apiKey").orEmpty()
        val secret = call.argument<String>("apiSecret").orEmpty()
        if (key.isBlank() || secret.isBlank()) {
            result.error("NOT_CONFIGURED", null, null)
            return
        }
        pending = result
        val token = ++generation
        try {
            val instance = sdk
            if (instance != null) {
                execute(instance, call, token)
            } else {
                val created = TreealPalmSdk.create(key, secret)
                sdk = created
                created.initialize(context, object : TreealInitializationCallback {
                    override fun onReady() {
                        if (token == generation) guarded(token) { execute(created, call, token) }
                    }
                    override fun onError(error: TreealPalmError) {
                        if (token != generation) return
                        fail(token, error)
                        release()
                    }
                })
            }
        } catch (error: Exception) { failUnexpected(token, error) }
          catch (error: LinkageError) { failUnexpected(token, error) }
    }

    private fun execute(instance: TreealPalmSdk, call: MethodCall, token: Int) {
        fun phase(value: String) {
            if (token == generation && pending != null) channel.invokeMethod("phase", mapOf(
                "operationId" to call.argument<String>("operationId"), "phase" to value))
        }
        fun identity(value: PalmIdentity, status: String = "identified") = finish(token,
            mapOf("status" to status, "userId" to value.userId, "userName" to value.userName))
        when (call.method) {
            "readPalm" -> instance.readPalm(object : PalmReadCallback {
                override fun onPalm(value: PalmIdentity) { identity(value) }
                override fun onNotEnrolled() { failCode(token, "NOT_ENROLLED") }
                override fun onError(error: TreealPalmError) { fail(token, error) }
            })
            "enrollByTerminal" -> {
                val name = call.argument<String>("name").orEmpty()
                if (name.isBlank()) { failCode(token, "INVALID_INPUT"); return }
                instance.enrollByTerminal(PalmEnrollmentRequest(name,
                    call.argument<String>("email"), call.argument<String>("phone")),
                    object : PalmEnrollmentCallback {
                        override fun onWaitingForPalm() { phase("palm") }
                        override fun onAlreadyEnrolled(value: PalmIdentity) { identity(value, "alreadyEnrolled") }
                        override fun onEnrollmentComplete(value: PalmEnrollment) {
                            finish(token, mapOf("status" to "enrolled", "userId" to value.userId, "userName" to name))
                        }
                        override fun onError(error: TreealPalmError) { fail(token, error) }
                    })
            }
            "enrollByQrCode" -> instance.enrollByQrCode(object : PalmQrEnrollmentCallback {
                override fun onWaitingForPalm() { phase("palm") }
                override fun onWaitingForQrCode() { phase("qr") }
                override fun onAlreadyEnrolled(value: PalmIdentity) { identity(value, "alreadyEnrolled") }
                override fun onEnrollmentComplete(value: PalmEnrollment) {
                    finish(token, mapOf("status" to "enrolled", "userId" to value.userId))
                }
                override fun onError(error: TreealPalmError) { fail(token, error) }
            })
            "readQrCode" -> instance.readQrCode(object : QrCodeCallback {
                override fun onQrCode(value: String) { finish(token, mapOf("scanCode" to value)) }
                override fun onError(error: TreealPalmError) { fail(token, error) }
            })
            "getModuleInfo" -> instance.getModuleInfo(object : TreealModuleInfoCallback {
                override fun onModuleInfo(value: TreealModuleInfo) {
                    finish(token, mapOf("serialNumber" to value.serialNumber,
                        "moduleAppVersion" to value.moduleAppVersion,
                        "deviceRomVersion" to value.deviceRomVersion,
                        "sdkVersion" to TreealPalmSdk.getVersion()))
                }
                override fun onError(error: TreealPalmError) { fail(token, error) }
            })
        }
    }

    private fun finish(token: Int, data: Any) {
        if (token != generation) return
        val result = pending ?: return
        pending = null
        result.success(data)
    }
    private fun fail(token: Int, error: TreealPalmError) {
        if (token != generation) return
        val result = pending ?: return
        pending = null
        result.error(error.code.name, null, mapOf("errorCode" to error.errorCode,
            "vendorCode" to error.vendorCode, "httpStatusCode" to error.httpStatusCode))
    }
    private fun failCode(token: Int, code: String, details: Map<String, String>? = null) {
        if (token != generation) return
        val result = pending ?: return
        pending = null
        result.error(code, null, details)
    }
    private fun guarded(token: Int, action: () -> Unit) {
        try { action() } catch (error: Exception) { failUnexpected(token, error) }
        catch (error: LinkageError) { failUnexpected(token, error) }
    }
    private fun failUnexpected(token: Int, error: Throwable) {
        if (token != generation) return
        failCode(token, "ANDROID_BRIDGE_ERROR", mapOf("nativeError" to error.javaClass.simpleName))
        release()
    }
    private fun release() {
        val previous = sdk
        sdk = null
        try { previous?.close() } catch (_: Exception) { }
        catch (_: LinkageError) { }
    }
    fun close() {
        ++generation
        val result = pending
        pending = null
        if (result != null) {
            try { sdk?.cancelCurrentOperation() } catch (_: Exception) {} catch (_: LinkageError) {}
        }
        release()
        result?.error("CANCELLED", null, null)
    }
    fun dispose() { close(); channel.setMethodCallHandler(null) }
}

