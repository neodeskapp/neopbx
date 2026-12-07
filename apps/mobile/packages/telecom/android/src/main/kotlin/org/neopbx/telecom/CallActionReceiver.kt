package org.neopbx.telecom

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * Receives Answer, Decline and Hang up actions from call notifications and the lock-screen UI.
 */
class CallActionReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        val callId = intent.getStringExtra(EXTRA_CALL_ID) ?: return
        val coordinator = TelecomRuntime.getCoordinator(context.applicationContext)
        when (intent.action) {
            ACTION_ANSWER -> {
                val connection = ConnectionRegistry.get(callId)
                if (connection != null) {
                    connection.onAnswer()
                } else {
                    coordinator.onSystemAnswer(callId)
                }
            }
            ACTION_DECLINE -> {
                val connection = ConnectionRegistry.get(callId)
                if (connection != null) {
                    connection.onReject()
                } else {
                    coordinator.onSystemDecline(callId)
                }
            }
            ACTION_HANGUP -> {
                val connection = ConnectionRegistry.get(callId)
                if (connection != null) {
                    connection.onDisconnect()
                } else {
                    coordinator.onSystemDisconnect(callId, WireEndReason.LOCAL_ENDED)
                }
            }
        }
    }

    companion object {
        const val ACTION_ANSWER = "org.neopbx.telecom.ACTION_ANSWER"
        const val ACTION_DECLINE = "org.neopbx.telecom.ACTION_DECLINE"
        const val ACTION_HANGUP = "org.neopbx.telecom.ACTION_HANGUP"
        const val EXTRA_CALL_ID = "org.neopbx.telecom.EXTRA_CALL_ID"
    }
}
