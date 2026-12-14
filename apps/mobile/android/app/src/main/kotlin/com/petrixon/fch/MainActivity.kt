package com.petrixon.fch

import android.content.pm.ActivityInfo
import android.content.pm.PackageManager
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        // Portrait before Flutter starts. The full-screen chart changes this
        // at runtime; do not also lock it in the manifest or that change is ignored.
        requestedOrientation = ActivityInfo.SCREEN_ORIENTATION_PORTRAIT
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        TrainingRuntimeBridge.attach(this, flutterEngine.dartExecutor.binaryMessenger)
        ProgramScreenCaptureBridge.attach(this, flutterEngine.dartExecutor.binaryMessenger)
    }

    override fun onDestroy() {
        ProgramScreenCaptureBridge.detach()
        TrainingRuntimeBridge.detach()
        super.onDestroy()
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == TrainingRuntimeBridge.REQUEST_NOTIFICATIONS) {
            val granted = grantResults.isNotEmpty() &&
                grantResults[0] == PackageManager.PERMISSION_GRANTED
            TrainingRuntimeBridge.onNotificationPermission(granted)
        }
    }
}
