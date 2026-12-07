package org.neopbx.app

import android.Manifest
import android.app.Activity
import android.content.Context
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
    private val prefs by lazy {
        activity.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
    }
    private var pendingMic: MethodChannel.Result? = null
    private var pendingNotifications: MethodChannel.Result? = null
    private var pendingBluetooth: MethodChannel.Result? = null
    private var askedMic = false
    private var askedNotifications = false
    private var askedBluetooth = false

    fun attach(messenger: BinaryMessenger) {
        MethodChannel(messenger, "org.neopbx.app/permissions").setMethodCallHandler { call, result ->
            when (call.method) {
                "microphoneStatus" -> result.success(microphoneState())
                "requestMicrophone" -> requestMicrophone(result)
                "notificationsStatus" -> result.success(notificationsState())
                "requestNotifications" -> requestNotifications(result)
                "bluetoothStatus" -> result.success(bluetoothState())
                "requestBluetooth" -> requestBluetooth(result)
                "openAppSettings" -> result.success(openSettings())
                else -> result.notImplemented()
            }
        }
    }

    private fun microphoneState(): String {
        val granted = ContextCompat.checkSelfPermission(activity, Manifest.permission.RECORD_AUDIO) ==
            PackageManager.PERMISSION_GRANTED
        if (granted) {
            if (prefs.getBoolean(KEY_MIC_DENIED, false)) {
                prefs.edit().remove(KEY_MIC_DENIED).apply()
            }
            return "granted"
        }
        return if (
            askedMic ||
            prefs.getBoolean(KEY_MIC_DENIED, false) ||
            ActivityCompat.shouldShowRequestPermissionRationale(activity, Manifest.permission.RECORD_AUDIO)
        ) {
            "denied"
        } else {
            "notDetermined"
        }
    }

    private fun requestMicrophone(result: MethodChannel.Result) {
        if (ContextCompat.checkSelfPermission(activity, Manifest.permission.RECORD_AUDIO) ==
            PackageManager.PERMISSION_GRANTED
        ) {
            if (prefs.getBoolean(KEY_MIC_DENIED, false)) {
                prefs.edit().remove(KEY_MIC_DENIED).apply()
            }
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
            if (prefs.getBoolean(KEY_NOTIFICATIONS_DENIED, false)) {
                prefs.edit().remove(KEY_NOTIFICATIONS_DENIED).apply()
            }
            return if (NotificationManagerCompat.from(activity).areNotificationsEnabled()) "granted" else "denied"
        }
        return if (
            askedNotifications ||
            prefs.getBoolean(KEY_NOTIFICATIONS_DENIED, false) ||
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

    private fun bluetoothState(): String {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) {
            return "granted"
        }
        val granted = ContextCompat.checkSelfPermission(activity, Manifest.permission.BLUETOOTH_CONNECT) ==
            PackageManager.PERMISSION_GRANTED
        if (granted) {
            if (prefs.getBoolean(KEY_BLUETOOTH_DENIED, false)) {
                prefs.edit().remove(KEY_BLUETOOTH_DENIED).apply()
            }
            return "granted"
        }
        return if (
            askedBluetooth ||
            prefs.getBoolean(KEY_BLUETOOTH_DENIED, false) ||
            ActivityCompat.shouldShowRequestPermissionRationale(activity, Manifest.permission.BLUETOOTH_CONNECT)
        ) {
            "denied"
        } else {
            "notDetermined"
        }
    }

    private fun requestBluetooth(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) {
            result.success("granted")
            return
        }
        if (ContextCompat.checkSelfPermission(activity, Manifest.permission.BLUETOOTH_CONNECT) ==
            PackageManager.PERMISSION_GRANTED
        ) {
            if (prefs.getBoolean(KEY_BLUETOOTH_DENIED, false)) {
                prefs.edit().remove(KEY_BLUETOOTH_DENIED).apply()
            }
            result.success("granted")
            return
        }
        askedBluetooth = true
        pendingBluetooth?.success("denied")
        pendingBluetooth = result
        ActivityCompat.requestPermissions(activity, arrayOf(Manifest.permission.BLUETOOTH_CONNECT), REQ_BLUETOOTH)
    }

    fun handleRequestResult(requestCode: Int, grantResults: IntArray) {
        val granted = grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED
        val state = if (granted) "granted" else "denied"
        when (requestCode) {
            REQ_MIC -> {
                if (granted) {
                    prefs.edit().remove(KEY_MIC_DENIED).apply()
                } else {
                    prefs.edit().putBoolean(KEY_MIC_DENIED, true).apply()
                }
                pendingMic?.success(state)
                pendingMic = null
            }
            REQ_NOTIFICATIONS -> {
                if (granted) {
                    prefs.edit().remove(KEY_NOTIFICATIONS_DENIED).apply()
                } else {
                    prefs.edit().putBoolean(KEY_NOTIFICATIONS_DENIED, true).apply()
                }
                pendingNotifications?.success(state)
                pendingNotifications = null
            }
            REQ_BLUETOOTH -> {
                if (granted) {
                    prefs.edit().remove(KEY_BLUETOOTH_DENIED).apply()
                } else {
                    prefs.edit().putBoolean(KEY_BLUETOOTH_DENIED, true).apply()
                }
                pendingBluetooth?.success(state)
                pendingBluetooth = null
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
        private const val PREFS_NAME = "org.neopbx.app.permissions"
        private const val KEY_MIC_DENIED = "mic_denied"
        private const val KEY_NOTIFICATIONS_DENIED = "notifications_denied"
        private const val KEY_BLUETOOTH_DENIED = "bluetooth_denied"
        private const val REQ_MIC = 4101
        private const val REQ_NOTIFICATIONS = 4102
        private const val REQ_BLUETOOTH = 4103
    }
}
