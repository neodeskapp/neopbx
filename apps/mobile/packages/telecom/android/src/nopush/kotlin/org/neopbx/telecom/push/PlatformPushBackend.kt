package org.neopbx.telecom.push

import android.content.Context
import org.neopbx.telecom.AndroidPushBackend

/**
 * Push backend compiled when google-services.json is absent.
 *
 * Firebase Messaging is compiled out and [isCompiledIn] is false. Simulated pushes still drive
 * the same [org.neopbx.telecom.TelecomCoordinator] push path.
 */
class PlatformPushBackend(@Suppress("UNUSED_PARAMETER") context: Context) : AndroidPushBackend {
    override val isCompiledIn: Boolean = false

    override fun fetchToken(onToken: (String?) -> Unit) {
        onToken(null)
    }
}
