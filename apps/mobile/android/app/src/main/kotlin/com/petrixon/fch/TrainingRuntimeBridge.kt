package com.petrixon.fch

import android.Manifest
import android.app.Activity
import android.content.pm.PackageManager
import android.os.Build
import android.view.WindowManager
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

object TrainingRuntimeBridge {
    private const val CHANNEL = "com.petrixon.fch/training_runtime"
    const val REQUEST_NOTIFICATIONS = 4101

    private var activity: MainActivity? = null
    private var channel: MethodChannel? = null
    private var pendingTitle: String? = null
    private var pendingBody: String? = null
    private var askedForNotifications = false

    fun attach(host: MainActivity, messenger: BinaryMessenger) {
        activity = host
        val methodChannel = MethodChannel(messenger, CHANNEL)
        channel = methodChannel
        methodChannel.setMethodCallHandler { call, result ->
            val current = activity
            if (current == null) {
                result.success(null)
                return@setMethodCallHandler
            }
            when (call.method) {
                "start", "update" -> {
                    val args = call.arguments as? Map<*, *>
                    val title = args?.get("title") as? String ?: "Training"
                    val body = args?.get("body") as? String ?: ""
                    show(current, title, body)
                    result.success(null)
                }
                "stop" -> {
                    pendingTitle = null
                    pendingBody = null
                    setKeepScreenOn(current, false) {
                        TrainingRuntimeService.stop(current)
                        result.success(null)
                    }
                }
                "setKeepScreenOn" -> {
                    val args = call.arguments as? Map<*, *>
                    val enabled = args?.get("enabled") as? Boolean ?: false
                    setKeepScreenOn(current, enabled) {
                        result.success(null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    fun detach() {
        channel?.setMethodCallHandler(null)
        channel = null
        activity = null
    }

    fun onNotificationPermission(granted: Boolean) {
        val host = activity
        val title = pendingTitle
        val body = pendingBody
        pendingTitle = null
        pendingBody = null
        if (granted && host != null && title != null && body != null) {
            TrainingRuntimeService.update(host, title, body)
        }
    }

    fun dispatch(action: String) {
        channel?.invokeMethod("action", action)
    }

    private fun show(host: Activity, title: String, body: String) {
        if (needsNotificationPermission(host)) {
            pendingTitle = title
            pendingBody = body
            if (!askedForNotifications && Build.VERSION.SDK_INT >= 33 && host is MainActivity) {
                askedForNotifications = true
                host.requestPermissions(
                    arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                    REQUEST_NOTIFICATIONS,
                )
            }
            return
        }
        TrainingRuntimeService.update(host, title, body)
    }

    private fun setKeepScreenOn(
        host: Activity,
        enabled: Boolean,
        done: () -> Unit,
    ) {
        host.runOnUiThread {
            if (enabled) {
                host.window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
            } else {
                host.window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
            }
            done()
        }
    }

    private fun needsNotificationPermission(host: Activity): Boolean {
        return Build.VERSION.SDK_INT >= 33 &&
            host.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) !=
            PackageManager.PERMISSION_GRANTED
    }
}
