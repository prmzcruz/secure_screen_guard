package com.example.secure_screen_guard

import android.app.Activity
import android.os.Build
import android.view.WindowManager
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Flutter plugin preventing screenshots/recording via FLAG_SECURE and emitting
 * screenshot-capture events on Android 14 (API 34+).
 */
class SecureScreenGuardPlugin :
    FlutterPlugin,
    ActivityAware,
    MethodChannel.MethodCallHandler,
    EventChannel.StreamHandler {

    private lateinit var methodChannel: MethodChannel
    private lateinit var eventChannel: EventChannel

    private var activity: Activity? = null
    private var eventSink: EventChannel.EventSink? = null
    private var protectionEnabled: Boolean = false
    private var appSwitcherShieldEnabled: Boolean = false
    private var screenCaptureCallback: Activity.ScreenCaptureCallback? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        methodChannel = MethodChannel(binding.binaryMessenger, METHOD_CHANNEL_NAME)
        methodChannel.setMethodCallHandler(this)

        eventChannel = EventChannel(binding.binaryMessenger, EVENT_CHANNEL_NAME)
        eventChannel.setStreamHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        methodChannel.setMethodCallHandler(null)
        eventChannel.setStreamHandler(null)
        unregisterScreenCaptureCallback()
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
        applyWindowFlags()
        if (eventSink != null) {
            registerScreenCaptureCallback()
        }
    }

    override fun onDetachedFromActivityForConfigChanges() {
        unregisterScreenCaptureCallback()
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = binding.activity
        applyWindowFlags()
        if (eventSink != null) {
            registerScreenCaptureCallback()
        }
    }

    override fun onDetachedFromActivity() {
        unregisterScreenCaptureCallback()
        activity = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "setEnabled" -> {
                protectionEnabled = call.argument<Boolean>("enabled") ?: false
                applyWindowFlags()
                result.success(null)
            }

            "isEnabled" -> {
                result.success(protectionEnabled)
            }

            "setAppSwitcherShield" -> {
                appSwitcherShieldEnabled = call.argument<Boolean>("enabled") ?: false
                applyWindowFlags()
                result.success(null)
            }

            "isScreenBeingRecorded" -> {
                // Android does not expose a general unprivileged API for active recording state.
                result.success(false)
            }

            else -> result.notImplemented()
        }
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        eventSink = events
        registerScreenCaptureCallback()
    }

    override fun onCancel(arguments: Any?) {
        unregisterScreenCaptureCallback()
        eventSink = null
    }

    private fun applyWindowFlags() {
        val currentActivity = activity ?: return
        val shouldSecure = protectionEnabled || appSwitcherShieldEnabled
        currentActivity.runOnUiThread {
            if (shouldSecure) {
                currentActivity.window?.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
            } else {
                currentActivity.window?.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
            }
        }
    }

    private fun registerScreenCaptureCallback() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.UPSIDE_DOWN_CAKE) return
        val currentActivity = activity ?: return
        if (screenCaptureCallback != null) return

        val callback = Activity.ScreenCaptureCallback {
            eventSink?.success(
                mapOf(
                    "type" to "screenshotTaken",
                    "timestampMs" to System.currentTimeMillis(),
                ),
            )
        }
        try {
            currentActivity.registerScreenCaptureCallback(currentActivity.mainExecutor, callback)
            screenCaptureCallback = callback
        } catch (_: SecurityException) {
            // Host app omitted android.permission.DETECT_SCREEN_CAPTURE.
        }
    }

    private fun unregisterScreenCaptureCallback() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.UPSIDE_DOWN_CAKE) return
        val currentActivity = activity ?: return
        val callback = screenCaptureCallback ?: return
        try {
            currentActivity.unregisterScreenCaptureCallback(callback)
        } catch (_: IllegalStateException) {
            // Activity already destroyed or callback not registered.
        }
        screenCaptureCallback = null
    }

    companion object {
        private const val METHOD_CHANNEL_NAME = "com.example.secure_screen_guard/methods"
        private const val EVENT_CHANNEL_NAME = "com.example.secure_screen_guard/events"
    }
}
