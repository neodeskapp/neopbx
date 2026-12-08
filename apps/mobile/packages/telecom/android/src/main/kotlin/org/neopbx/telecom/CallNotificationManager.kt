package org.neopbx.telecom

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import androidx.core.app.NotificationCompat
import androidx.core.app.Person

/**
 * Manages notification channels, full-screen incoming CallStyle notifications,
 * ongoing call notifications and the phoneCall foreground service.
 */
class CallNotificationManager(context: Context) : NotificationPort {
    private val appContext = context.applicationContext
    private val notificationManager =
        appContext.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

    override fun ensureChannels(config: WireTelecomConfig) {
        // Silent: the app's ringer rings (CallRinger), following the ring volume, silent and
        // vibrate mode and Do Not Disturb, and loops until the call is answered or ends. A
        // channel sound plays once and would ring twice with the ringer.
        val incomingChannel = NotificationChannel(
            CHANNEL_INCOMING_CALLS,
            TelecomLabels.channelIncoming,
            NotificationManager.IMPORTANCE_HIGH,
        ).apply {
            description = "Full-screen incoming call alerts for ${config.appName}"
            lockscreenVisibility = Notification.VISIBILITY_PUBLIC
            enableVibration(false)
            setSound(null, null)
        }

        val ongoingChannel = NotificationChannel(
            CHANNEL_ONGOING_CALLS,
            TelecomLabels.channelOngoing,
            NotificationManager.IMPORTANCE_LOW,
        ).apply {
            description = "Active and held calls for ${config.appName}"
            lockscreenVisibility = Notification.VISIBILITY_PUBLIC
            setSound(null, null)
            enableVibration(false)
        }

        // The first channel rang with its own sound; a channel's sound cannot change.
        notificationManager.deleteNotificationChannel(OLD_CHANNEL_INCOMING_CALLS)
        notificationManager.createNotificationChannel(incomingChannel)
        notificationManager.createNotificationChannel(ongoingChannel)
    }

    override fun showIncomingCallNotification(
        callId: String,
        callerName: String,
        handle: String,
        hasVideo: Boolean,
    ) {
        val notification = buildIncomingCallNotification(callId, callerName, handle, hasVideo)
        val notificationId = notificationIdFor(callId)
        startForegroundWithNotification(
            notificationId = notificationId,
            notification = notification,
            allowDirectFallback = true,
        )
    }

    override fun showOngoingCallNotification(
        callId: String,
        callerName: String,
        handle: String,
        isHeld: Boolean,
        isMuted: Boolean,
    ) {
        val notification = buildOngoingCallNotification(callId, callerName, handle, isHeld, isMuted)
        val notificationId = notificationIdFor(callId)
        // Android 14 requires CallStyle.forOngoingCall notifications (which have no
        // fullScreenIntent) to be posted only through Service.startForeground().
        startForegroundWithNotification(
            notificationId = notificationId,
            notification = notification,
            allowDirectFallback = false,
        )
    }

    override fun cancelCallNotification(callId: String) {
        val notificationId = notificationIdFor(callId)
        CallForegroundService.cancelDetachedNotification(notificationManager, notificationId)
    }

    override fun stopForegroundIfIdle() {
        CallForegroundService.stop(appContext)
    }

    fun buildIncomingCallNotification(
        callId: String,
        callerName: String,
        handle: String,
        hasVideo: Boolean,
    ): Notification {
        val caller = Person.Builder()
            .setName(callerName)
            .setImportant(true)
            .build()

        // Answer opens the incoming call screen, which answers and opens the app: a call
        // answered from a visible screen gets the microphone in the background, a call answered
        // by a broadcast does not (Android's while-in-use rules for foreground services).
        val answerIntent = Intent(appContext, IncomingCallActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP
            putExtra(IncomingCallActivity.EXTRA_CALL_ID, callId)
            putExtra(IncomingCallActivity.EXTRA_CALLER_NAME, callerName)
            putExtra(IncomingCallActivity.EXTRA_HANDLE, handle)
            putExtra(IncomingCallActivity.EXTRA_HAS_VIDEO, hasVideo)
            putExtra(IncomingCallActivity.EXTRA_ANSWER, true)
        }
        val answerPendingIntent = PendingIntent.getActivity(
            appContext,
            requestCode(callId, 1),
            answerIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val declineIntent = Intent(appContext, CallActionReceiver::class.java).apply {
            action = CallActionReceiver.ACTION_DECLINE
            putExtra(CallActionReceiver.EXTRA_CALL_ID, callId)
        }
        val declinePendingIntent = PendingIntent.getBroadcast(
            appContext,
            requestCode(callId, 2),
            declineIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val fullScreenIntent = Intent(appContext, IncomingCallActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP
            putExtra(IncomingCallActivity.EXTRA_CALL_ID, callId)
            putExtra(IncomingCallActivity.EXTRA_CALLER_NAME, callerName)
            putExtra(IncomingCallActivity.EXTRA_HANDLE, handle)
            putExtra(IncomingCallActivity.EXTRA_HAS_VIDEO, hasVideo)
        }
        val fullScreenPendingIntent = PendingIntent.getActivity(
            appContext,
            requestCode(callId, 3),
            fullScreenIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val callStyle = NotificationCompat.CallStyle.forIncomingCall(
            caller,
            declinePendingIntent,
            answerPendingIntent,
        ).setIsVideo(hasVideo)

        val subtitle = if (handle.isNotBlank() && handle != callerName) handle else TelecomLabels.incomingCall

        return NotificationCompat.Builder(appContext, CHANNEL_INCOMING_CALLS)
            .setSmallIcon(TelecomRuntime.smallIcon(android.R.drawable.sym_call_incoming))
            .apply { TelecomRuntime.accentColor(appContext)?.let { setColor(it) } }
            .setContentTitle(callerName)
            .setContentText(subtitle)
            .setCategory(NotificationCompat.CATEGORY_CALL)
            .setPriority(NotificationCompat.PRIORITY_MAX)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setOngoing(true)
            .setAutoCancel(false)
            .setContentIntent(fullScreenPendingIntent)
            .setFullScreenIntent(fullScreenPendingIntent, true)
            .setStyle(callStyle)
            .build()
    }

    fun buildOngoingCallNotification(
        callId: String,
        callerName: String,
        handle: String,
        isHeld: Boolean,
        isMuted: Boolean,
    ): Notification {
        val caller = Person.Builder()
            .setName(callerName)
            .setImportant(true)
            .build()

        val hangUpIntent = Intent(appContext, CallActionReceiver::class.java).apply {
            action = CallActionReceiver.ACTION_HANGUP
            putExtra(CallActionReceiver.EXTRA_CALL_ID, callId)
        }
        val hangUpPendingIntent = PendingIntent.getBroadcast(
            appContext,
            requestCode(callId, 4),
            hangUpIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val statusText = when {
            isHeld && isMuted -> TelecomLabels.onHoldMuted
            isHeld -> TelecomLabels.onHold
            isMuted -> TelecomLabels.muted
            handle.isNotBlank() && handle != callerName -> handle
            else -> TelecomLabels.inCall
        }

        val launchIntent = appContext.packageManager.getLaunchIntentForPackage(appContext.packageName)
        val contentPendingIntent = if (launchIntent != null) {
            PendingIntent.getActivity(
                appContext,
                requestCode(callId, 5),
                launchIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
        } else {
            null
        }

        val builder = NotificationCompat.Builder(appContext, CHANNEL_ONGOING_CALLS)
            .setSmallIcon(TelecomRuntime.smallIcon(android.R.drawable.sym_action_call))
            .apply { TelecomRuntime.accentColor(appContext)?.let { setColor(it) } }
            .setContentTitle(callerName)
            .setContentText(statusText)
            .setCategory(NotificationCompat.CATEGORY_CALL)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setOngoing(true)
            .setAutoCancel(false)
            .setStyle(NotificationCompat.CallStyle.forOngoingCall(caller, hangUpPendingIntent))

        if (contentPendingIntent != null) {
            builder.setContentIntent(contentPendingIntent)
        }
        return builder.build()
    }

    private fun startForegroundWithNotification(
        notificationId: Int,
        notification: Notification,
        allowDirectFallback: Boolean,
    ) {
        val started = CallForegroundService.startOrUpdate(
            context = appContext,
            notificationId = notificationId,
            notification = notification,
            wantsMicrophone = !allowDirectFallback,
        )
        if (!started && allowDirectFallback) {
            try {
                notificationManager.notify(notificationId, notification)
            } catch (_: SecurityException) {
                // POST_NOTIFICATIONS not granted yet on Android 13+.
            }
        }
    }

    companion object {
        const val CHANNEL_INCOMING_CALLS = "neopbx_incoming_calls_silent"
        private const val OLD_CHANNEL_INCOMING_CALLS = "neopbx_incoming_calls"
        const val CHANNEL_ONGOING_CALLS = "neopbx_ongoing_calls"

        fun notificationIdFor(callId: String): Int {
            return 41000 + (callId.hashCode() and 0x0FFF)
        }

        private fun requestCode(callId: String, salt: Int): Int {
            return ((callId.hashCode() and 0x0FFFFFFF) xor (salt shl 24))
        }
    }
}
