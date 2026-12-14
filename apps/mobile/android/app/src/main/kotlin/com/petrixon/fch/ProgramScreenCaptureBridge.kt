package com.petrixon.fch

import android.view.WindowManager
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

object ProgramScreenCaptureBridge {
    private const val METHOD_CHANNEL = "com.petrixon.fch/program_screen_capture"
    private const val EVENT_CHANNEL = "com.petrixon.fch/program_screen_capture/events"

    private var activity: MainActivity? = null
    private var methodChannel: MethodChannel? = null
    private var eventChannel: EventChannel? = null
    private var secureFlagEnabled = false

    fun attach(host: MainActivity, messenger: BinaryMessenger) {
        activity = host
        val channel = MethodChannel(messenger, METHOD_CHANNEL)
        methodChannel = channel
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "setEnabled" -> {
                    val enabled = call.arguments as? Boolean ?: false
                    setSecureFlag(enabled)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
        eventChannel = EventChannel(messenger, EVENT_CHANNEL).apply {
            setStreamHandler(
                object : EventChannel.StreamHandler {
                    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                        // Android uses FLAG_SECURE; no capture-state events needed.
                    }

                    override fun onCancel(arguments: Any?) {}
                },
            )
        }
    }

    fun detach() {
        setSecureFlag(false)
        methodChannel?.setMethodCallHandler(null)
        methodChannel = null
        eventChannel?.setStreamHandler(null)
        eventChannel = null
        activity = null
    }

    private fun setSecureFlag(enabled: Boolean) {
        if (secureFlagEnabled == enabled) {
            return
        }
        secureFlagEnabled = enabled
        val host = activity ?: return
        host.runOnUiThread {
            if (enabled) {
                host.window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
            } else {
                host.window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
            }
        }
    }
}