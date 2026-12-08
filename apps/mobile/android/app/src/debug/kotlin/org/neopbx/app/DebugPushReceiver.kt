package org.neopbx.app

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import org.neopbx.telecom.TelecomRuntime

/**
 * Debug builds only: the test entry that stands in for Firebase Cloud Messaging, which the
 * emulator in CI does not have. Only a sender holding DUMP (adb's shell) may send it.
 *
 * - `org.neopbx.app.debug.PUSH_TOKEN` with the extra `token`: use it as this install's push token.
 * - `org.neopbx.app.debug.PUSH` with the string extras `handle`, `server_id` and `kind`: one
 *   data message, handled as the Firebase service handles it.
 */
class DebugPushReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            ACTION_TOKEN -> {
                val token = intent.getStringExtra("token").orEmpty()
                if (token.isNotEmpty()) TelecomRuntime.useTestPushToken(context, token)
            }
            ACTION_PUSH -> {
                val data = HashMap<String, String>()
                for (key in listOf("handle", "server_id", "kind")) {
                    intent.getStringExtra(key)?.let { data[key] = it }
                }
                TelecomRuntime.handlePushData(context, data)
            }
        }
    }

    companion object {
        const val ACTION_TOKEN = "org.neopbx.app.debug.PUSH_TOKEN"
        const val ACTION_PUSH = "org.neopbx.app.debug.PUSH"
    }
}
