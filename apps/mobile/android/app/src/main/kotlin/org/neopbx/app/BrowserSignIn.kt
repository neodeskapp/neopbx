package org.neopbx.app

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * The channel org.neopbx.app/browser_sign_in: opens an identity provider's
 * sign-in in the default browser and answers the address the page sent the
 * browser back to (org.neopbx.app:/sign-in?..., which comes to MainActivity
 * through its intent filter). Closing the browser or starting a new sign-in
 * ends the pending one with null.
 */
class BrowserSignIn(private val activity: Activity) {
    private val mainHandler = Handler(Looper.getMainLooper())
    private var pending: MethodChannel.Result? = null
    private var scheme: String? = null
    private var leftActivity = false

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
            leftActivity = false
            val intent = Intent(Intent.ACTION_VIEW, Uri.parse(url)).addCategory(Intent.CATEGORY_BROWSABLE)
            try {
                activity.startActivity(intent)
            } catch (e: Exception) {
                pending = null
                result.error("no_browser", e.message, null)
            }
        }
    }

    fun handleRedirect(intent: Intent): Boolean {
        val data = intent.data ?: return false
        if (data.scheme != scheme || !data.host.isNullOrEmpty() || data.path != "/sign-in") return false
        val waiting = pending
        pending = null
        leftActivity = false
        waiting?.success(data.toString())
        return true
    }

    fun onActivityPaused() {
        if (pending != null) {
            leftActivity = true
        }
    }

    fun onActivityResumed() {
        if (!leftActivity || pending == null) return
        val waiting = pending
        mainHandler.post {
            if (leftActivity && pending === waiting) {
                pending = null
                leftActivity = false
                waiting?.success(null)
            }
        }
    }

    fun detach() {
        mainHandler.removeCallbacksAndMessages(null)
        pending = null
        leftActivity = false
    }
}
