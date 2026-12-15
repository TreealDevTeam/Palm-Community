package com.palmterminalrn

import android.content.Context
import com.facebook.react.ReactPackage
import com.facebook.react.bridge.*
import com.facebook.react.modules.core.DeviceEventManagerModule
import com.facebook.react.uimanager.ViewManager
import id.treeal.palm.TreealPalmSdk
import id.treeal.palm.api.*

class PalmSdkPackage : ReactPackage {
  override fun createNativeModules(context: ReactApplicationContext) = listOf(PalmSdkModule(context))
  override fun createViewManagers(context: ReactApplicationContext): List<ViewManager<*, *>> = emptyList()
}

class PalmSdkModule(private val app: ReactApplicationContext) : ReactContextBaseJavaModule(app) {
  private val vehiclePlates = app.getSharedPreferences("vehicle_plates", Context.MODE_PRIVATE)
  private var sdk: TreealPalmSdk? = null
  private var active = false
  private var generation = 0
  private var pendingPromise: Promise? = null

  override fun getName() = "PalmSdk"
  @ReactMethod fun addListener(eventName: String) {}
  @ReactMethod fun removeListeners(count: Int) {}

  @ReactMethod fun getVehiclePlate(userId: String, promise: Promise) {
    promise.resolve(vehiclePlates.getString(userId, null))
  }

  @ReactMethod fun saveVehiclePlate(userId: String, plate: String, promise: Promise) {
    if (userId.isBlank() || !VEHICLE_PLATE.matches(plate)) {
      promise.reject("INVALID_PLATE", "Invalid vehicle plate or user ID")
      return
    }
    if (vehiclePlates.edit().putString(userId, plate).commit()) {
      promise.resolve(null)
    } else {
      promise.reject("PLATE_SAVE_FAILED", "Could not save the vehicle plate")
    }
  }

  @ReactMethod fun execute(method: String, input: ReadableMap, promise: Promise) {
    if (method !in setOf("readPalm", "enrollByTerminal", "enrollByQrCode", "getModuleInfo")) {
      promise.reject("UNSUPPORTED_OPERATION", "Unsupported palm operation"); return
    }
    if (active) { promise.reject("OPERATION_IN_PROGRESS", "A palm operation is already running"); return }
    val key = BuildConfig.TREEAL_API_KEY
    val secret = BuildConfig.TREEAL_API_SECRET
    if (key.isBlank() || secret.isBlank()) { promise.reject("NOT_CONFIGURED", "Treeal credentials are not configured"); return }
    active = true
    pendingPromise = promise
    val token = ++generation
    fun finish(data: WritableMap) { if (token == generation && active) { active = false; pendingPromise = null; promise.resolve(data) } }
    fun fail(error: TreealPalmError) { if (token == generation && active) { active = false; pendingPromise = null; promise.reject(error.code.name, error.code.name, Arguments.createMap().apply { putInt("errorCode", error.errorCode); putInt("vendorCode", error.vendorCode); putInt("httpStatusCode", error.httpStatusCode) }) } }
    fun identity(id: String, name: String?, status: String) = finish(Arguments.createMap().apply { putString("status", status); putString("userId", id); if (name != null) putString("userName", name) })
    try {
      val ready = sdk
      val action: (TreealPalmSdk) -> Unit = { instance -> when (method) {
        "readPalm" -> instance.readPalm(object : PalmReadCallback {
          override fun onPalm(value: PalmIdentity) = identity(value.userId, value.userName, "identified")
          override fun onNotEnrolled() { if (token == generation && active) { active = false; pendingPromise = null; promise.reject("NOT_ENROLLED", "Palm is not enrolled") } }
          override fun onError(error: TreealPalmError) = fail(error)
        })
        "enrollByTerminal" -> {
          val personName = input.getString("name")?.trim().orEmpty()
          if (personName.isBlank()) { active = false; pendingPromise = null; promise.reject("INVALID_INPUT", "Name is required") }
          else instance.enrollByTerminal(PalmEnrollmentRequest(personName, input.stringOrNull("email"), input.stringOrNull("phone")), object : PalmEnrollmentCallback {
            override fun onWaitingForPalm() { emitPhase(token, "palm") }
            override fun onAlreadyEnrolled(value: PalmIdentity) { identity(value.userId, value.userName, "alreadyEnrolled") }
            override fun onEnrollmentComplete(value: PalmEnrollment) { identity(value.userId, personName, "enrolled") }
            override fun onError(error: TreealPalmError) { fail(error) }
          })
        }
        "enrollByQrCode" -> instance.enrollByQrCode(object : PalmQrEnrollmentCallback {
          override fun onWaitingForPalm() = emitPhase(token, "palm")
          override fun onWaitingForQrCode() = emitPhase(token, "qr")
          override fun onAlreadyEnrolled(value: PalmIdentity) = identity(value.userId, value.userName, "alreadyEnrolled")
          override fun onEnrollmentComplete(value: PalmEnrollment) = identity(value.userId, null, "enrolled")
          override fun onError(error: TreealPalmError) = fail(error)
        })
        "getModuleInfo" -> instance.getModuleInfo(object : TreealModuleInfoCallback {
          override fun onModuleInfo(value: TreealModuleInfo) = finish(Arguments.createMap().apply { putString("serialNumber", value.serialNumber); putString("moduleAppVersion", value.moduleAppVersion); putString("deviceRomVersion", value.deviceRomVersion); putString("sdkVersion", TreealPalmSdk.getVersion()) })
          override fun onError(error: TreealPalmError) = fail(error)
        })
      } }
      if (ready != null) action(ready) else {
        val created = TreealPalmSdk.create(key, secret); sdk = created
        created.initialize(app, object : TreealInitializationCallback {
          override fun onReady() { if (token == generation && active) action(created) }
          override fun onError(error: TreealPalmError) = fail(error)
        })
      }
    } catch (e: Exception) { active = false; pendingPromise = null; promise.reject("DEVICE_NOT_READY", e.message, e) }
      catch (e: LinkageError) { active = false; pendingPromise = null; promise.reject("DEVICE_NOT_READY", e.message, e) }
  }

  @ReactMethod fun cancel(promise: Promise) {
    val running = active
    generation++; active = false
    pendingPromise?.reject("CANCELLED", "Operation cancelled")
    pendingPromise = null
    if (running) {
      try { sdk?.cancelCurrentOperation() } catch (_: Exception) {} catch (_: LinkageError) {}
    }
    try { sdk?.close() } catch (_: Exception) {} catch (_: LinkageError) {}
    sdk = null; promise.resolve(null)
  }
  private fun emitPhase(token: Int, phase: String) { if (token == generation && active) app.getJSModule(DeviceEventManagerModule.RCTDeviceEventEmitter::class.java).emit("PalmPhase", Arguments.createMap().apply { putString("phase", phase) }) }
  private fun ReadableMap.stringOrNull(key: String): String? = if (hasKey(key) && !isNull(key)) getString(key) else null

  private companion object {
    val VEHICLE_PLATE = Regex("[A-Z]{3}(?:-[0-9]{4}|[0-9][A-Z][0-9]{2})")
  }
}
