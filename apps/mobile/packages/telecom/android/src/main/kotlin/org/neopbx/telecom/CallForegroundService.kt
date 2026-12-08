package org.neopbx.telecom

import android.Manifest
import android.app.Notification
import android.app.NotificationManager
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.util.Log
import androidx.core.app.NotificationCompat
import androidx.core.app.ServiceCompat
import androidx.core.content.ContextCompat

/**
 * Foreground service keeping incoming and active calls alive in the background.
 *
 * It always has the type phoneCall (paired with FOREGROUND_SERVICE_PHONE_CALL and
 * MANAGE_OWN_CALLS), which Android allows from a background push wake on Android 14+. It adds
 * the type microphone (FOREGROUND_SERVICE_MICROPHONE) whenever it may: RECORD_AUDIO is granted
 * and the app is visible, which is the case when a call is placed or answered in the app, on the
 * screen over the lock screen or from the notification (which opens that screen). Without the
 * microphone type Android hands the app silence from the microphone as soon as it leaves the
 * screen, and the other side hears nothing.
 *
 * Always satisfies startForeground() in onStartCommand() before stopping when a call ends while
 * startForegroundService() is still in flight, preventing ForegroundServiceDidNotStartInTimeException.
 */
class CallForegroundService : Service() {

    private var lastStartId: Int = 0
    private var stoppedSelf: Boolean = false
    private var failedToStart: Boolean = false
    private var hasMicrophoneType: Boolean = false
    private var backgroundMicAttempted: Boolean = false
    private var loggedStart: Boolean = false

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
        runOnMain {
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
                CallDiagnostics.record("fgs_stop")
                ServiceCompat.stopForeground(this, ServiceCompat.STOP_FOREGROUND_REMOVE)
                stopSelfResult(stopStartId)
            }
        }
    }

    private fun promoteToForeground(notificationId: Int, notification: Notification) {
        val visibleAllowed = microphoneAllowed(this)
        val tryBackgroundMic = !visibleAllowed &&
            !hasMicrophoneType &&
            !backgroundMicAttempted &&
            synchronized(stateLock) { activeWantsMicrophone } &&
            hasRecordAudioPermission(this)
        if (tryBackgroundMic) {
            backgroundMicAttempted = true
        }
        val withMicrophone = hasMicrophoneType || visibleAllowed || tryBackgroundMic
        try {
            ServiceCompat.startForeground(
                this,
                notificationId,
                notification,
                foregroundTypes(withMicrophone),
            )
            if (withMicrophone != hasMicrophoneType || !loggedStart) {
                CallDiagnostics.record("fgs_foreground", "microphone=$withMicrophone")
            }
            hasMicrophoneType = withMicrophone
            loggedStart = true
            return
        } catch (error: RuntimeException) {
            if (withMicrophone) {
                // Android refused the microphone type (app not visible any more): keep the call
                // alive as a phone call and add the microphone when the app is visible again.
                CallDiagnostics.record("fgs_microphone_refused", error.javaClass.simpleName)
                try {
                    ServiceCompat.startForeground(
                        this,
                        notificationId,
                        notification,
                        foregroundTypes(false),
                    )
                    hasMicrophoneType = false
                    return
                } catch (fallbackError: RuntimeException) {
                    Log.e(TAG, "Failed to enter phoneCall foreground state", fallbackError)
                }
            } else {
                Log.e(TAG, "Failed to enter phoneCall foreground state", error)
            }
            CallDiagnostics.record("fgs_failed", error.javaClass.simpleName)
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

    /** Adds the microphone type once the app is visible again during a call. */
    internal fun refreshForVisibility() {
        runOnMain {
            backgroundMicAttempted = false
            if (hasMicrophoneType || !microphoneAllowed(this)) return@runOnMain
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

    private fun buildFallbackNotification(): Notification {
        return NotificationCompat.Builder(this, CallNotificationManager.CHANNEL_ONGOING_CALLS)
            .setSmallIcon(TelecomRuntime.smallIcon(android.R.drawable.sym_action_call))
            .apply { TelecomRuntime.accentColor(this@CallForegroundService)?.let { setColor(it) } }
            .setContentTitle("NeoPBX")
            .setContentText(TelecomLabels.inCall)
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
        private var activeWantsMicrophone: Boolean = false

        private fun runOnMain(block: () -> Unit) {
            if (Looper.myLooper() == Looper.getMainLooper()) {
                block()
            } else {
                mainHandler.post(block)
            }
        }

        /** The service's types: phone call, and the microphone when [withMicrophone]. */
        fun foregroundTypes(withMicrophone: Boolean): Int {
            var types = ServiceInfo.FOREGROUND_SERVICE_TYPE_PHONE_CALL
            if (withMicrophone && Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                types = types or ServiceInfo.FOREGROUND_SERVICE_TYPE_MICROPHONE
            }
            return types
        }

        private fun hasRecordAudioPermission(context: Context): Boolean {
            return context.checkSelfPermission(Manifest.permission.RECORD_AUDIO) ==
                PackageManager.PERMISSION_GRANTED
        }

        /** Android lets the service add the microphone type while the app is visible. */
        fun microphoneAllowed(context: Context): Boolean {
            return hasRecordAudioPermission(context) && AppVisibility.isVisible
        }

        /** Called when the app becomes visible: a running call service adds the microphone. */
        fun onAppVisible() {
            val existing = synchronized(stateLock) { runningInstance }
            existing?.refreshForVisibility()
        }

        fun startOrUpdate(
            context: Context,
            notificationId: Int,
            notification: Notification,
            wantsMicrophone: Boolean = false,
        ): Boolean {
            val existing: CallForegroundService?
            val needStart: Boolean
            synchronized(stateLock) {
                activeNotificationId = notificationId
                activeNotification = notification
                activeWantsMicrophone = wantsMicrophone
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
                activeWantsMicrophone = false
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
