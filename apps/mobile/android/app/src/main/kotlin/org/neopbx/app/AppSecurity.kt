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
class AppSecurity {
    private var currentActivity: Activity? = null
    private var lastEnabled: Boolean = true
    private var lastBlockScreenshots: Boolean = false

    fun bindActivity(activity: Activity) {
        currentActivity = activity
        applyTo(activity, enabled = lastEnabled, blockScreenshots = lastBlockScreenshots)
    }

    fun unbindActivity(activity: Activity) {
        if (currentActivity === activity) {
            currentActivity = null
        }
    }

    fun applyProtection(enabled: Boolean, blockScreenshots: Boolean) {
        lastEnabled = enabled
        lastBlockScreenshots = blockScreenshots
        val act = currentActivity ?: return
        applyTo(act, enabled = enabled, blockScreenshots = blockScreenshots)
    }

    private fun applyTo(activity: Activity, enabled: Boolean, blockScreenshots: Boolean) {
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
    }

    fun attach(messenger: BinaryMessenger) {
        MethodChannel(messenger, "org.neopbx.app/app_security").setMethodCallHandler { call, result ->
            when (call.method) {
                "setScreenProtection" -> {
                    val enabled = call.argument<Boolean>("enabled") ?: false
                    val blockScreenshots = call.argument<Boolean>("blockScreenshots") ?: enabled
                    lastEnabled = enabled
                    lastBlockScreenshots = blockScreenshots
                    val act = currentActivity
                    if (act != null && !act.isFinishing && !act.isDestroyed) {
                        act.runOnUiThread {
                            if (currentActivity === act && !act.isDestroyed) {
                                applyTo(act, enabled = enabled, blockScreenshots = blockScreenshots)
                            }
                            result.success(null)
                        }
                    } else {
                        result.success(null)
                    }
                }
                "elapsedRealtimeMs" -> result.success(SystemClock.elapsedRealtime())
                else -> result.notImplemented()
            }
        }
    }
}
