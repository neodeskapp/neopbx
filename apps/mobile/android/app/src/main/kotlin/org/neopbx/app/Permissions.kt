package org.neopbx.app

import android.Manifest
import android.app.Activity
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import androidx.core.app.ActivityCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * The channel org.neopbx.app/permissions: checks and asks for microphone and
 * notification permissions, and opens the phone's settings for NeoPBX.
 */
class Permissions(private val activity: Activity) {
    private var pendingMic: MethodChannel.Result? = null
    private var pendingNotifications: MethodChannel.Result? = null
    private var askedMic = false
    private var askedNotifications = false

    fun attach(messenger: BinaryMessenger) {
        MethodChannel(messenger, "org.neopbx.app/permissions").setMethodCallHandler { call, result ->
            when (call.method) {
                "microphoneStatus" -> result.success(microphoneState())
                "requestMicrophone" -> requestMicrophone(result)
                "notificationsStatus" -> result.success(notificationsState())
                "requestNotifications" -> requestNotifications(result)
                "openAppSettings" -> result.success(openSettings())
                else -> result.notImplemented()
            }
        }
    }

    private fun microphoneState(): String {
        val granted = ContextCompat.checkSelfPermission(activity, Manifest.permission.RECORD_AUDIO) ==
            PackageManager.PERMISSION_GRANTED
        if (granted) return "granted"
        return if (askedMic || ActivityCompat.shouldShowRequestPermissionRationale(activity, Manifest.permission.RECORD_AUDIO)) {
            "denied"
        } else {
            "notDetermined"
        }
    }

    private fun requestMicrophone(result: MethodChannel.Result) {
        if (ContextCompat.checkSelfPermission(activity, Manifest.permission.RECORD_AUDIO) ==
            PackageManager.PERMISSION_GRANTED
        ) {
            result.success("granted")
            return
        }
        askedMic = true
        pendingMic?.success("denied")
        pendingMic = result
        ActivityCompat.requestPermissions(activity, arrayOf(Manifest.permission.RECORD_AUDIO), REQ_MIC)
    }

    private fun notificationsState(): String {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
            return if (NotificationManagerCompat.from(activity).areNotificationsEnabled()) "granted" else "denied"
        }
        val granted = ContextCompat.checkSelfPermission(activity, Manifest.permission.POST_NOTIFICATIONS) ==
            PackageManager.PERMISSION_GRANTED
        if (granted) {
            return if (NotificationManagerCompat.from(activity).areNotificationsEnabled()) "granted" else "denied"
        }
        return if (askedNotifications ||
            ActivityCompat.shouldShowRequestPermissionRationale(activity, Manifest.permission.POST_NOTIFICATIONS)
        ) {
            "denied"
        } else {
            "notDetermined"
        }
    }

    private fun requestNotifications(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
            result.success(notificationsState())
            return
        }
        if (ContextCompat.checkSelfPermission(activity, Manifest.permission.POST_NOTIFICATIONS) ==
            PackageManager.PERMISSION_GRANTED
        ) {
            result.success(notificationsState())
            return
        }
        askedNotifications = true
        pendingNotifications?.success("denied")
        pendingNotifications = result
        ActivityCompat.requestPermissions(activity, arrayOf(Manifest.permission.POST_NOTIFICATIONS), REQ_NOTIFICATIONS)
    }

    fun handleRequestResult(requestCode: Int, grantResults: IntArray) {
        val granted = grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED
        val state = if (granted) "granted" else "denied"
        when (requestCode) {
            REQ_MIC -> {
                pendingMic?.success(state)
                pendingMic = null
            }
            REQ_NOTIFICATIONS -> {
                pendingNotifications?.success(state)
                pendingNotifications = null
            }
        }
    }

    private fun openSettings(): Boolean {
        val intent = Intent(
            Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
            Uri.fromParts("package", activity.packageName, null)
        ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        return try {
            activity.startActivity(intent)
            true
        } catch (_: Exception) {
            false
        }
    }

    companion object {
        private const val REQ_MIC = 4101
        private const val REQ_NOTIFICATIONS = 4102
    }
}
