package org.neopbx.telecom

import android.app.Notification
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder
import androidx.core.app.ServiceCompat
import androidx.core.content.ContextCompat

/**
 * Foreground service of type phoneCall keeping incoming and active calls alive in the background.
 *
 * Uses FOREGROUND_SERVICE_TYPE_PHONE_CALL only (paired with FOREGROUND_SERVICE_PHONE_CALL and
 * MANAGE_OWN_CALLS) so incoming calls can start from background push wakes on Android 14+ without
 * requiring runtime RECORD_AUDIO permission before the call is answered.
 */
class CallForegroundService : Service() {

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_STOP) {
            ServiceCompat.stopForeground(this, ServiceCompat.STOP_FOREGROUND_REMOVE)
            stopSelf()
            return START_NOT_STICKY
        }

        val notificationId = intent?.getIntExtra(EXTRA_NOTIFICATION_ID, DEFAULT_NOTIFICATION_ID)
            ?: DEFAULT_NOTIFICATION_ID
        val notification = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            intent?.getParcelableExtra(EXTRA_NOTIFICATION, Notification::class.java)
        } else {
            @Suppress("DEPRECATION")
            intent?.getParcelableExtra(EXTRA_NOTIFICATION)
        }

        if (notification != null) {
            try {
                ServiceCompat.startForeground(
                    this,
                    notificationId,
                    notification,
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_PHONE_CALL,
                )
            } catch (_: SecurityException) {
                stopSelf()
            }
        }
        return START_STICKY
    }

    companion object {
        private const val DEFAULT_NOTIFICATION_ID = 41001
        const val ACTION_START_OR_UPDATE = "org.neopbx.telecom.ACTION_START_OR_UPDATE"
        const val ACTION_STOP = "org.neopbx.telecom.ACTION_STOP"
        const val EXTRA_NOTIFICATION_ID = "org.neopbx.telecom.EXTRA_NOTIFICATION_ID"
        const val EXTRA_NOTIFICATION = "org.neopbx.telecom.EXTRA_NOTIFICATION"

        fun startOrUpdate(context: Context, notificationId: Int, notification: Notification) {
            val intent = Intent(context, CallForegroundService::class.java).apply {
                action = ACTION_START_OR_UPDATE
                putExtra(EXTRA_NOTIFICATION_ID, notificationId)
                putExtra(EXTRA_NOTIFICATION, notification)
            }
            ContextCompat.startForegroundService(context, intent)
        }

        fun stop(context: Context) {
            val intent = Intent(context, CallForegroundService::class.java).apply {
                action = ACTION_STOP
            }
            context.stopService(intent)
        }
    }
}
