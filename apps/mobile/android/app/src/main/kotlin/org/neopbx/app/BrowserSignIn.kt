package org.neopbx.app

import android.app.Activity
import android.content.Intent
import android.net.Uri
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * The channel org.neopbx.app/browser_sign_in: opens an identity provider's
 * sign-in in the default browser and answers the address the page sent the
 * browser back to (org.neopbx.app:/sign-in?..., which comes to MainActivity
 * through its intent filter). A new sign-in ends the one before with null.
 */
class BrowserSignIn(private val activity: Activity) {
    private var pending: MethodChannel.Result? = null
    private var scheme: String? = null

    fun attach(messenger: BinaryMessenger) {
        MethodChannel(messenger, "org.neopbx.app/browser_sign_in").setMethodCallHandler { call, result ->
            if (call.method != "authenticate") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            val url = call.argument<String>("url")
            val callbackScheme = call.argument<String>("callbackScheme")
            if (url == null || callbackScheme == null) {
                result.error("bad_arguments", "url and callbackScheme are needed", null)
                return@setMethodCallHandler
            }
            pending?.success(null)
            pending = result
            scheme = callbackScheme
            val intent = Intent(Intent.ACTION_VIEW, Uri.parse(url)).addCategory(Intent.CATEGORY_BROWSABLE)
            try {
                activity.startActivity(intent)
            } catch (e: Exception) {
                pending = null
                result.error("no_browser", e.message, null)
            }
        }
    }

    fun handleRedirect(intent: Intent) {
        val data = intent.data ?: return
        if (data.scheme != scheme) return
        pending?.success(data.toString())
        pending = null
    }
}
