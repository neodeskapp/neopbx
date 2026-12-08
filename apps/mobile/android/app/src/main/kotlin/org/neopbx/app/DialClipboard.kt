package org.neopbx.app

import android.app.Activity
import android.content.ClipDescription
import android.content.ClipboardManager
import android.content.Context
import android.os.Build
import android.text.Html
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Channel `org.neopbx.app/clipboard`:
 * probes the clipboard on resume for smart paste after inspecting
 * [ClipDescription] metadata (MIME type, `EXTRA_IS_SENSITIVE`, and timestamp to
 * avoid re-reading an unchanged clip), and reads plain text directly on
 * explicit user Paste without coercing `content://` or `file://` URIs.
 * Clipboard text is never logged or stored.
 */
class DialClipboard(private val activity: Activity) : MethodChannel.MethodCallHandler {
    private val appContext: Context = activity.applicationContext
    private var channel: MethodChannel? = null

    fun attach(messenger: BinaryMessenger) {
        channel = MethodChannel(messenger, "org.neopbx.app/clipboard").also {
            it.setMethodCallHandler(this)
        }
    }

    fun detach() {
        channel?.setMethodCallHandler(null)
        channel = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "probe" -> {
                val lastSeenToken = call.argument<String>("lastSeenToken")
                runProbe(lastSeenToken, result, allowFocusRetry = true)
            }
            "readText" -> result.success(readClipboardText())
            else -> result.notImplemented()
        }
    }

    private fun runProbe(lastSeenToken: String?, result: MethodChannel.Result, allowFocusRetry: Boolean) {
        if (channel == null || activity.isFinishing || activity.isDestroyed) {
            result.success(mapOf("status" to "none"))
            return
        }

        // On Android 10+, clipboard content reads return null until the activity
        // has window focus; delay briefly once if resumed just before focus.
        if (!activity.hasWindowFocus() && allowFocusRetry) {
            val decor = activity.window?.decorView
            if (decor != null) {
                decor.postDelayed({ runProbe(lastSeenToken, result, allowFocusRetry = false) }, 120L)
                return
            }
        }

        val cm = appContext.getSystemService(Context.CLIPBOARD_SERVICE) as? ClipboardManager
        if (cm == null || !cm.hasPrimaryClip()) {
            result.success(mapOf("status" to "none"))
            return
        }

        // Inspecting primaryClipDescription does not trigger Android 12+'s
        // clipboard access toast.
        val desc = cm.primaryClipDescription
        if (desc == null) {
            result.success(mapOf("status" to "none"))
            return
        }

        val ts = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) desc.timestamp else 0L
        val token = if (ts > 0L) ts.toString() else null
        if (token != null && token == lastSeenToken) {
            result.success(mapOf("status" to "unchanged", "token" to token))
            return
        }

        // Password managers set EXTRA_IS_SENSITIVE ("android.content.extra.IS_SENSITIVE")
        // on Android 9-12 as well as Android 13+; check the key on every API level.
        if (desc.extras?.getBoolean(EXTRA_IS_SENSITIVE_KEY, false) == true) {
            result.success(mapOf("status" to "none", "token" to token))
            return
        }

        if (!desc.hasMimeType(ClipDescription.MIMETYPE_TEXT_PLAIN)) {
            result.success(mapOf("status" to "none", "token" to token))
            return
        }

        if (!activity.hasWindowFocus()) {
            // Leave token unset so the next resume/focus attempt can inspect it.
            result.success(mapOf("status" to "none"))
            return
        }

        val clip = try {
            cm.primaryClip
        } catch (_: Throwable) {
            null
        }
        if (clip == null || clip.itemCount == 0) {
            result.success(mapOf("status" to "none", "token" to token))
            return
        }

        // Read direct CharSequence text only and check length before converting
        // to String; never coerce content URIs on resume.
        val rawSeq = clip.getItemAt(0)?.text
        if (rawSeq == null || rawSeq.length > MAX_SMART_PASTE_CHARS || rawSeq.isBlank()) {
            result.success(mapOf("status" to "none", "token" to token))
            return
        }

        result.success(mapOf("status" to "text", "token" to token, "text" to rawSeq.toString()))
    }

    private fun readClipboardText(): String? {
        return try {
            val cm = appContext.getSystemService(Context.CLIPBOARD_SERVICE) as? ClipboardManager
                ?: return null
            val clip = cm.primaryClip ?: return null
            if (clip.itemCount == 0) return null
            val item = clip.getItemAt(0) ?: return null
            // Read inline text (or short HTML fallback) directly; never call
            // coerceToText(Context), which would open content:// or file:// URIs
            // through this app's ContentResolver.
            val direct = item.text
            if (direct != null) {
                return if (direct.length <= MAX_PASTE_CHARS) direct.toString() else ""
            }
            val html = item.htmlText
            if (html != null) {
                if (html.length > MAX_PASTE_CHARS * 2) return ""
                val plain = Html.fromHtml(html, Html.FROM_HTML_MODE_LEGACY)
                return if (plain.length <= MAX_PASTE_CHARS) plain.toString() else ""
            }
            null
        } catch (_: Throwable) {
            null
        }
    }

    private companion object {
        const val EXTRA_IS_SENSITIVE_KEY = "android.content.extra.IS_SENSITIVE"
        const val MAX_SMART_PASTE_CHARS = 160
        const val MAX_PASTE_CHARS = 4096
    }
}
