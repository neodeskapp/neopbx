package org.neopbx.app

import android.app.Activity
import android.os.Build
import android.os.SystemClock
import android.view.WindowManager
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * The channel org.neopbx.app/app_security: hides app content from the Android
 * app switcher (setRecentsScreenshotEnabled on Android 13+, FLAG_SECURE on
 * Android 9-12 and whenever biometric app lock is on), and answers monotonic
 * uptime including deep sleep for timeout checks.
 */
class AppSecurity(private val activity: Activity) {
    fun attach(messenger: BinaryMessenger) {
        MethodChannel(messenger, "org.neopbx.app/app_security").setMethodCallHandler { call, result ->
            when (call.method) {
                "setScreenProtection" -> {
                    val enabled = call.argument<Boolean>("enabled") ?: false
                    val blockScreenshots = call.argument<Boolean>("blockScreenshots") ?: enabled
                    activity.runOnUiThread {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                            activity.setRecentsScreenshotEnabled(!enabled)
                            if (blockScreenshots) {
                                activity.window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                            } else {
                                activity.window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                            }
                        } else {
                            if (enabled || blockScreenshots) {
                                activity.window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                            } else {
                                activity.window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                            }
                        }
                        result.success(null)
                    }
                }
                "elapsedRealtimeMs" -> result.success(SystemClock.elapsedRealtime())
                else -> result.notImplemented()
            }
        }
    }
}
