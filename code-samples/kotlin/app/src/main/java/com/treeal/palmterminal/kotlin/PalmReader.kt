package com.treeal.palmterminal.kotlin

import android.content.Context
import android.os.Handler
import android.os.Looper
import id.treeal.palm.TreealPalmSdk
import id.treeal.palm.api.*

internal enum class PalmOperation { READ, TERMINAL, QR, READ_QR, MODULE_INFO }
internal sealed interface PalmResult
internal data class Identity(val id: String, val name: String?, val enrolled: Boolean = false) : PalmResult
internal data class QrContent(val text: String) : PalmResult
internal data class ModuleInfo(val serial: String, val app: String, val rom: String) : PalmResult
internal data class Enrollment(val name: String, val email: String, val phone: String)

internal class PalmReader(private val context: Context) {
    private val main = Handler(Looper.getMainLooper())
    private var sdk: TreealPalmSdk? = null
    private var generation = 0
    private var busy = false

    fun start(
        operation: PalmOperation,
        enrollment: Enrollment?,
        phase: (String) -> Unit,
        success: (PalmResult) -> Unit,
        failure: (String) -> Unit
    ) {
        if (busy) { failure("OPERATION_IN_PROGRESS"); return }
        if (BuildConfig.TREEAL_API_KEY.isBlank() || BuildConfig.TREEAL_API_SECRET.isBlank()) {
            failure("NOT_CONFIGURED")
            return
        }
        val request = ++generation
        busy = true
        fun deliver(action: () -> Unit) {
            main.post { if (request == generation && busy) action() }
        }
        fun finish(result: PalmResult) = deliver {
            busy = false
            success(result)
        }
        fun fail(code: String) = deliver {
            busy = false
            failure(code)
        }
        fun begin(instance: TreealPalmSdk) {
            try {
                when (operation) {
                    PalmOperation.READ_QR -> instance.readQrCode(object : QrCodeCallback {
                        override fun onQrCode(value: String) = finish(QrContent(value))
                        override fun onError(error: TreealPalmError) = fail(error.code.name)
                    })
                    PalmOperation.MODULE_INFO -> instance.getModuleInfo(object : TreealModuleInfoCallback {
                        override fun onModuleInfo(value: TreealModuleInfo) = finish(
                            ModuleInfo(value.serialNumber, value.moduleAppVersion, value.deviceRomVersion)
                        )
                        override fun onError(error: TreealPalmError) = fail(error.code.name)
                    })
                    PalmOperation.READ -> instance.readPalm(object : PalmReadCallback {
                        override fun onPalm(value: PalmIdentity) = finish(Identity(value.userId, value.userName))
                        override fun onNotEnrolled() = fail("NOT_ENROLLED")
                        override fun onError(error: TreealPalmError) = fail(error.code.name)
                    })
                    PalmOperation.TERMINAL -> {
                        val input = requireNotNull(enrollment)
                        instance.enrollByTerminal(
                            PalmEnrollmentRequest(input.name, input.email, input.phone),
                            object : PalmEnrollmentCallback {
                                override fun onWaitingForPalm() = deliver { phase("palm") }
                                override fun onAlreadyEnrolled(value: PalmIdentity) = finish(Identity(value.userId, value.userName))
                                override fun onEnrollmentComplete(value: PalmEnrollment) = finish(Identity(value.userId, input.name, true))
                                override fun onError(error: TreealPalmError) = fail(error.code.name)
                            })
                    }
                    PalmOperation.QR -> instance.enrollByQrCode(object : PalmQrEnrollmentCallback {
                        override fun onWaitingForPalm() = deliver { phase("palm") }
                        override fun onWaitingForQrCode() = deliver { phase("qr") }
                        override fun onAlreadyEnrolled(value: PalmIdentity) = finish(Identity(value.userId, value.userName))
                        override fun onEnrollmentComplete(value: PalmEnrollment) = finish(Identity(value.userId, null, true))
                        override fun onError(error: TreealPalmError) = fail(error.code.name)
                    })
                }
            } catch (_: Exception) {
                fail("DEVICE_NOT_READY")
            } catch (_: LinkageError) {
                fail("DEVICE_NOT_READY")
            }
        }
        try {
            val ready = sdk
            if (ready != null) {
                begin(ready)
            } else {
                val created = TreealPalmSdk.create(BuildConfig.TREEAL_API_KEY, BuildConfig.TREEAL_API_SECRET)
                sdk = created
                created.initialize(context, object : TreealInitializationCallback {
                    override fun onReady() = deliver { begin(created) }
                    override fun onError(error: TreealPalmError) = deliver {
                        cancel()
                        failure(error.code.name)
                    }
                })
            }
        } catch (_: Exception) {
            cancel()
            failure("DEVICE_NOT_READY")
        } catch (_: LinkageError) {
            cancel()
            failure("DEVICE_NOT_READY")
        }
    }

    fun version(): String = try {
        TreealPalmSdk.getVersion()
    } catch (_: LinkageError) {
        "—"
    }

    fun cancel() {
        val running = busy
        ++generation
        busy = false
        val previous = sdk
        sdk = null
        if (running) {
            try { previous?.cancelCurrentOperation() } catch (_: Exception) { } catch (_: LinkageError) { }
        }
        try { previous?.close() } catch (_: Exception) { } catch (_: LinkageError) { }
    }
}
