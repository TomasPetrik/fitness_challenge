package com.petrixon.fch

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder

class TrainingRuntimeService : Service() {
    private var foreground = false

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onDestroy() {
        foreground = false
        super.onDestroy()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_PAUSE -> {
                TrainingRuntimeBridge.dispatch("pause")
                return START_STICKY
            }
            ACTION_STOP -> {
                TrainingRuntimeBridge.dispatch("stop")
                return START_STICKY
            }
        }
        val title = intent?.getStringExtra(EXTRA_TITLE) ?: "Training"
        val body = intent?.getStringExtra(EXTRA_BODY) ?: ""
        val notification = notification(title, body)
        if (foreground) {
            getSystemService(NotificationManager::class.java)
                .notify(NOTIFICATION_ID, notification)
            return START_STICKY
        }
        try {
            if (Build.VERSION.SDK_INT >= 34) {
                startForeground(
                    NOTIFICATION_ID,
                    notification,
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE,
                )
            } else {
                startForeground(NOTIFICATION_ID, notification)
            }
            foreground = true
        } catch (_: SecurityException) {
            stopSelf()
            return START_NOT_STICKY
        }
        return START_STICKY
    }

    private fun notification(title: String, body: String): Notification {
        val manager = getSystemService(NotificationManager::class.java)
        if (Build.VERSION.SDK_INT >= 26) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "Training",
                NotificationManager.IMPORTANCE_LOW,
            )
            channel.description = "Keeps the timer and voice running"
            manager.createNotificationChannel(channel)
        }
        val open = PendingIntent.getActivity(
            this,
            0,
            Intent(this, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val builder = if (Build.VERSION.SDK_INT >= 26) {
            Notification.Builder(this, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
        }
        builder
            .setSmallIcon(R.drawable.ic_training)
            .setContentTitle(title)
            .setContentText(body)
            .setContentIntent(open)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .addAction(action("Pause", ACTION_PAUSE, 1))
            .addAction(action("Stop", ACTION_STOP, 2))
        if (Build.VERSION.SDK_INT >= 31) {
            builder.setCategory(Notification.CATEGORY_WORKOUT)
            builder.setForegroundServiceBehavior(Notification.FOREGROUND_SERVICE_IMMEDIATE)
        }
        return builder.build()
    }

    private fun action(label: String, action: String, requestCode: Int): Notification.Action {
        @Suppress("DEPRECATION")
        return Notification.Action.Builder(0, label, serviceIntent(action, requestCode)).build()
    }

    private fun serviceIntent(action: String, requestCode: Int): PendingIntent {
        val intent = Intent(this, TrainingRuntimeService::class.java).setAction(action)
        return PendingIntent.getService(
            this,
            requestCode,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    companion object {
        private const val CHANNEL_ID = "training_runtime"
        private const val NOTIFICATION_ID = 41
        private const val EXTRA_TITLE = "title"
        private const val EXTRA_BODY = "body"
        private const val ACTION_PAUSE = "com.petrixon.fch.PAUSE"
        private const val ACTION_STOP = "com.petrixon.fch.STOP"

        fun update(context: Context, title: String, body: String) {
            val intent = Intent(context, TrainingRuntimeService::class.java)
                .putExtra(EXTRA_TITLE, title)
                .putExtra(EXTRA_BODY, body)
            if (Build.VERSION.SDK_INT >= 26) {
                context.startForegroundService(intent)
            } else {
                context.startService(intent)
            }
        }

        fun stop(context: Context) {
            context.stopService(Intent(context, TrainingRuntimeService::class.java))
        }
    }
}
