package org.neopbx.telecom.push

import com.google.firebase.messaging.FirebaseMessagingService
import com.google.firebase.messaging.RemoteMessage
import org.neopbx.telecom.TelecomRuntime

/**
 * Receives high-priority Firebase data messages and forwards them into [TelecomRuntime].
 *
 * Compiled only when google-services.json is present in the host app.
 */
class TelecomFirebaseMessagingService : FirebaseMessagingService() {

    override fun onNewToken(token: String) {
        super.onNewToken(token)
        TelecomRuntime.getCoordinator(applicationContext).onNewFcmToken(token)
    }

    override fun onMessageReceived(message: RemoteMessage) {
        super.onMessageReceived(message)
        if (message.data.isEmpty()) {
            return
        }
        TelecomRuntime.getCoordinator(applicationContext).handleFcmDataMessage(message.data)
    }
}
