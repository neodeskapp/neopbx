package org.neopbx.telecom

import android.app.Notification
import android.app.NotificationManager
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.util.Log
import androidx.core.app.NotificationCompat
import androidx.core.app.ServiceCompat
import androidx.core.content.ContextCompat

/**
 * Foreground service of type phoneCall keeping incoming and active calls alive in the background.
 *
 * Uses FOREGROUND_SERVICE_TYPE_PHONE_CALL only (paired with FOREGROUND_SERVICE_PHONE_CALL and
 * MANAGE_OWN_CALLS) so incoming calls can start from background push wakes on Android 14+ without
 * requiring runtime RECORD_AUDIO permission before the call is answered.
 *
 * Always satisfies startForeground() in onStartCommand() before stopping when a call ends while
 * startForegroundService() is still in flight, preventing ForegroundServiceDidNotStartInTimeException.
 */
class CallForegroundService : Service() {

    private var lastStartId: Int = 0
    private var stoppedSelf: Boolean = false
    private var failedToStart: Boolean = false

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val notificationId: Int
        val notification: Notification

        synchronized(stateLock) {
            lastStartId = startId
            stoppedSelf = false
            failedToStart = false
            runningInstance = this
            startInFlight = false
            notificationId = activeNotificationId
            notification = activeNotification ?: buildFallbackNotification()
        }

        // Android requires startForeground() for every startForegroundService() call, even when
        // the call already ended before onStartCommand() ran.
        promoteToForeground(notificationId, notification)

        val latestAfterPromote: Pair<Int, Notification>?
        val stopStartId: Int?
        synchronized(stateLock) {
            if (runningInstance !== this) {
                latestAfterPromote = null
                stopStartId = null
            } else if (!shouldRunForeground) {
                runningInstance = null
                stoppedSelf = true
                latestAfterPromote = null
                stopStartId = lastStartId
            } else if (activeNotificationId != notificationId || activeNotification !== notification) {
                latestAfterPromote = activeNotification?.let { activeNotificationId to it }
                stopStartId = null
            } else {
                latestAfterPromote = null
                stopStartId = null
            }
        }

        if (stopStartId != null) {
            ServiceCompat.stopForeground(this, ServiceCompat.STOP_FOREGROUND_REMOVE)
            stopSelfResult(stopStartId)
            return START_NOT_STICKY
        }
        if (latestAfterPromote != null) {
            promoteToForeground(latestAfterPromote.first, latestAfterPromote.second)
        }
        return START_NOT_STICKY
    }

    override fun onDestroy() {
        val restartContext: Context?
        synchronized(stateLock) {
            val wasRunning = runningInstance === this
            if (wasRunning) {
                runningInstance = null
            }
            if (wasRunning && !stoppedSelf) {
                startInFlight = false
            }
            if (!failedToStart &&
                shouldRunForeground &&
                activeNotification != null &&
                runningInstance == null &&
                !startInFlight
            ) {
                startInFlight = true
                restartContext = applicationContext
            } else {
                restartContext = null
            }
        }
        super.onDestroy()
        if (restartContext != null) {
            requestForegroundStart(restartContext)
        }
    }

    internal fun updateNotification() {
        mainHandler.post {
            val latest = synchronized(stateLock) {
                if (runningInstance === this && shouldRunForeground) {
                    activeNotification?.let { activeNotificationId to it }
                } else {
                    null
                }
            }
            if (latest != null) {
                promoteToForeground(latest.first, latest.second)
            }
        }
    }

    internal fun stopFromCaller() {
        mainHandler.post {
            val stopStartId = synchronized(stateLock) {
                if (runningInstance === this && !shouldRunForeground) {
                    runningInstance = null
                    stoppedSelf = true
                    lastStartId
                } else {
                    null
                }
            }
            if (stopStartId != null) {
                ServiceCompat.stopForeground(this, ServiceCompat.STOP_FOREGROUND_REMOVE)
                stopSelfResult(stopStartId)
            }
        }
    }

    private fun promoteToForeground(notificationId: Int, notification: Notification) {
        try {
            ServiceCompat.startForeground(
                this,
                notificationId,
                notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_PHONE_CALL,
            )
        } catch (error: RuntimeException) {
            Log.e(TAG, "Failed to enter phoneCall foreground state", error)
            val stopStartId = synchronized(stateLock) {
                if (runningInstance === this) {
                    runningInstance = null
                }
                stoppedSelf = true
                failedToStart = true
                lastStartId
            }
            if (stopStartId > 0) {
                stopSelfResult(stopStartId)
            } else {
                stopSelf()
            }
        }
    }

    private fun buildFallbackNotification(): Notification {
        return NotificationCompat.Builder(this, CallNotificationManager.CHANNEL_ONGOING_CALLS)
            .setSmallIcon(android.R.drawable.sym_action_call)
            .setContentTitle("NeoPBX")
            .setContentText("Call in progress")
            .setCategory(NotificationCompat.CATEGORY_CALL)
            .setOngoing(true)
            .build()
    }

    companion object {
        private const val TAG = "CallForegroundService"
        private const val DEFAULT_NOTIFICATION_ID = 41001
        const val ACTION_START_OR_UPDATE = "org.neopbx.telecom.ACTION_START_OR_UPDATE"

        private val stateLock = Any()
        private val mainHandler = Handler(Looper.getMainLooper())

        private var runningInstance: CallForegroundService? = null
        private var startInFlight: Boolean = false
        private var shouldRunForeground: Boolean = false
        private var activeNotificationId: Int = DEFAULT_NOTIFICATION_ID
        private var activeNotification: Notification? = null

        fun startOrUpdate(
            context: Context,
            notificationId: Int,
            notification: Notification,
        ): Boolean {
            val existing: CallForegroundService?
            val needStart: Boolean
            synchronized(stateLock) {
                activeNotificationId = notificationId
                activeNotification = notification
                shouldRunForeground = true
                existing = runningInstance
                if (existing == null && !startInFlight) {
                    startInFlight = true
                    needStart = true
                } else {
                    needStart = false
                }
            }

            if (existing != null) {
                existing.updateNotification()
                return true
            }
            if (needStart) {
                return requestForegroundStart(context.applicationContext)
            }
            return true
        }

        fun stop(context: Context) {
            val existing: CallForegroundService?
            synchronized(stateLock) {
                shouldRunForeground = false
                existing = runningInstance
            }
            // If startInFlight is true and existing is null, onStartCommand() will fulfill
            // startForeground() and stop itself immediately. Never call context.stopService()
            // before onStartCommand() runs.
            existing?.stopFromCaller()
        }

        fun cancelDetachedNotification(
            notificationManager: NotificationManager,
            notificationId: Int,
        ) {
            val canCancelNow = synchronized(stateLock) {
                !shouldRunForeground || activeNotificationId != notificationId
            }
            if (canCancelNow) {
                notificationManager.cancel(notificationId)
            }
            mainHandler.post {
                val safeToCancel = synchronized(stateLock) {
                    !shouldRunForeground || activeNotificationId != notificationId
                }
                if (safeToCancel) {
                    notificationManager.cancel(notificationId)
                }
            }
        }

        private fun requestForegroundStart(appContext: Context): Boolean {
            val intent = Intent(appContext, CallForegroundService::class.java).apply {
                action = ACTION_START_OR_UPDATE
            }
            return try {
                ContextCompat.startForegroundService(appContext, intent)
                true
            } catch (error: RuntimeException) {
                synchronized(stateLock) {
                    startInFlight = false
                }
                Log.w(TAG, "Unable to start CallForegroundService from current app state", error)
                false
            }
        }
    }
}
