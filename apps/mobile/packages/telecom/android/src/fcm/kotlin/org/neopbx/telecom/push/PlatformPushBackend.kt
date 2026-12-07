package org.neopbx.telecom.push

import android.content.Context
import com.google.firebase.messaging.FirebaseMessaging
import org.neopbx.telecom.AndroidPushBackend

/**
 * Push backend compiled when google-services.json is supplied by the host app.
 */
class PlatformPushBackend(@Suppress("UNUSED_PARAMETER") context: Context) : AndroidPushBackend {
    override val isCompiledIn: Boolean = true

    override fun fetchToken(onToken: (String?) -> Unit) {
        FirebaseMessaging.getInstance().token
            .addOnSuccessListener { token -> onToken(token) }
            .addOnFailureListener { onToken(null) }
    }
}
