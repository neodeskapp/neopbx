package org.neopbx.app

import android.content.Intent
import android.net.Uri
import android.os.Handler
import android.os.Looper
import androidx.activity.ComponentActivity
import androidx.activity.result.ActivityResultLauncher
import androidx.browser.auth.AuthTabIntent
import androidx.browser.customtabs.CustomTabsClient
import androidx.browser.customtabs.CustomTabsIntent
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * The channel org.neopbx.app/browser_sign_in: opens an identity provider's
 * sign-in in Chrome Auth Tab when supported, falling back to Custom Tabs and
 * then the default browser, and answers the return URL (including its
 * fragment, e.g. org.neopbx.app:/sign-in#code=...&state=...). Closing the
 * browser or starting a new sign-in ends the pending one with null.
 */
class BrowserSignIn(private val activity: ComponentActivity) {
    private val mainHandler = Handler(Looper.getMainLooper())
    private var channel: MethodChannel? = null
    private var authTabLauncher: ActivityResultLauncher<Intent>? = null
    private var pending: MethodChannel.Result? = null
    private var scheme: String? = null
    private var usingAuthTab = false
    private var leftActivity = false

    fun registerLauncher() {
        authTabLauncher = AuthTabIntent.registerActivityResultLauncher(activity) { result ->
            handleAuthTabResult(result)
        }
    }

    fun attach(messenger: BinaryMessenger) {
        val ch = MethodChannel(messenger, "org.neopbx.app/browser_sign_in")
        channel = ch
        ch.setMethodCallHandler { call, result ->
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

            val uri = Uri.parse(url)
            val browserPackage = CustomTabsClient.getPackageName(activity, null)
            val launcher = authTabLauncher
            if (browserPackage != null &&
                launcher != null &&
                CustomTabsClient.isAuthTabSupported(activity, browserPackage)
            ) {
                usingAuthTab = true
                try {
                    AuthTabIntent.Builder().build().launch(launcher, uri, callbackScheme)
                    return@setMethodCallHandler
                } catch (_: Exception) {
                    // Fall back to Custom Tabs or ACTION_VIEW if Auth Tab launch fails.
                    usingAuthTab = false
                }
            }

            usingAuthTab = false
            if (browserPackage != null) {
                try {
                    val customTabs = CustomTabsIntent.Builder().build()
                    customTabs.intent.`package` = browserPackage
                    customTabs.launchUrl(activity, uri)
                    return@setMethodCallHandler
                } catch (_: Exception) {
                    // Fall back to ACTION_VIEW when Custom Tabs cannot launch.
                }
            }

            val intent = Intent(Intent.ACTION_VIEW, uri).addCategory(Intent.CATEGORY_BROWSABLE)
            try {
                activity.startActivity(intent)
            } catch (e: Exception) {
                pending = null
                result.error("no_browser", e.message, null)
            }
        }
    }

    private fun handleAuthTabResult(result: AuthTabIntent.AuthResult) {
        val waiting = pending
        pending = null
        usingAuthTab = false
        leftActivity = false
        if (result.resultCode == AuthTabIntent.RESULT_OK && result.resultUri != null) {
            waiting?.success(result.resultUri.toString())
        } else {
            waiting?.success(null)
        }
    }

    fun handleRedirect(intent: Intent): Boolean {
        val data = intent.data ?: return false
        val validPath = data.path == "/sign-in" || data.path == "/oauth/callback"
        if (data.scheme != scheme || !data.host.isNullOrEmpty() || !validPath) return false
        val waiting = pending
        pending = null
        usingAuthTab = false
        leftActivity = false
        waiting?.success(data.toString())
        return true
    }

    fun onActivityPaused() {
        if (pending != null && !usingAuthTab) {
            leftActivity = true
        }
    }

    fun onActivityResumed() {
        if (!leftActivity || pending == null || usingAuthTab) return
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
        channel?.setMethodCallHandler(null)
        channel = null
        mainHandler.removeCallbacksAndMessages(null)
        pending?.success(null)
        pending = null
        usingAuthTab = false
        leftActivity = false
    }
}
