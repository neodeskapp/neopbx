package org.neopbx.app

import android.Manifest
import android.app.Activity
import android.app.NotificationManager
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
class Permissions(context: Context) {
    private val appContext: Context = context.applicationContext
    private val prefs by lazy {
        appContext.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
    }
    private var currentActivity: Activity? = null
    private var pendingMic: MethodChannel.Result? = null
    private var pendingNotifications: MethodChannel.Result? = null
    private var pendingBluetooth: MethodChannel.Result? = null
    private var askedMic = false
    private var askedNotifications = false
    private var askedBluetooth = false

    fun bindActivity(activity: Activity) {
        currentActivity = activity
    }

    fun unbindActivity(activity: Activity) {
        if (currentActivity === activity) {
            currentActivity = null
            pendingMic?.success(microphoneState())
            pendingMic = null
            pendingNotifications?.success(notificationsState())
            pendingNotifications = null
            pendingBluetooth?.success(bluetoothState())
            pendingBluetooth = null
        }
    }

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
                "callsHeldByDoNotDisturb" -> result.success(callsHeldByDoNotDisturb())
                "openDoNotDisturbSettings" -> result.success(openDoNotDisturbSettings())
                else -> result.notImplemented()
            }
        }
    }

    private fun microphoneState(): String {
        val granted = ContextCompat.checkSelfPermission(appContext, Manifest.permission.RECORD_AUDIO) ==
            PackageManager.PERMISSION_GRANTED
        if (granted) {
            if (prefs.getBoolean(KEY_MIC_DENIED, false)) {
                prefs.edit().remove(KEY_MIC_DENIED).apply()
            }
            return "granted"
        }
        val act = currentActivity
        return if (
            askedMic ||
            prefs.getBoolean(KEY_MIC_DENIED, false) ||
            (act != null && ActivityCompat.shouldShowRequestPermissionRationale(act, Manifest.permission.RECORD_AUDIO))
        ) {
            "denied"
        } else {
            "notDetermined"
        }
    }

    private fun requestMicrophone(result: MethodChannel.Result) {
        if (ContextCompat.checkSelfPermission(appContext, Manifest.permission.RECORD_AUDIO) ==
            PackageManager.PERMISSION_GRANTED
        ) {
            if (prefs.getBoolean(KEY_MIC_DENIED, false)) {
                prefs.edit().remove(KEY_MIC_DENIED).apply()
            }
            result.success("granted")
            return
        }
        val act = currentActivity
        if (act == null) {
            result.success(microphoneState())
            return
        }
        askedMic = true
        pendingMic?.success("denied")
        pendingMic = result
        ActivityCompat.requestPermissions(act, arrayOf(Manifest.permission.RECORD_AUDIO), REQ_MIC)
    }

    private fun notificationsState(): String {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
            return if (NotificationManagerCompat.from(appContext).areNotificationsEnabled()) "granted" else "denied"
        }
        val granted = ContextCompat.checkSelfPermission(appContext, Manifest.permission.POST_NOTIFICATIONS) ==
            PackageManager.PERMISSION_GRANTED
        if (granted) {
            if (prefs.getBoolean(KEY_NOTIFICATIONS_DENIED, false)) {
                prefs.edit().remove(KEY_NOTIFICATIONS_DENIED).apply()
            }
            return if (NotificationManagerCompat.from(appContext).areNotificationsEnabled()) "granted" else "denied"
        }
        val act = currentActivity
        return if (
            askedNotifications ||
            prefs.getBoolean(KEY_NOTIFICATIONS_DENIED, false) ||
            (act != null && ActivityCompat.shouldShowRequestPermissionRationale(act, Manifest.permission.POST_NOTIFICATIONS))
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
        if (ContextCompat.checkSelfPermission(appContext, Manifest.permission.POST_NOTIFICATIONS) ==
            PackageManager.PERMISSION_GRANTED
        ) {
            result.success(notificationsState())
            return
        }
        val act = currentActivity
        if (act == null) {
            result.success(notificationsState())
            return
        }
        askedNotifications = true
        pendingNotifications?.success("denied")
        pendingNotifications = result
        ActivityCompat.requestPermissions(act, arrayOf(Manifest.permission.POST_NOTIFICATIONS), REQ_NOTIFICATIONS)
    }

    private fun bluetoothState(): String {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) {
            return "granted"
        }
        val granted = ContextCompat.checkSelfPermission(appContext, Manifest.permission.BLUETOOTH_CONNECT) ==
            PackageManager.PERMISSION_GRANTED
        if (granted) {
            if (prefs.getBoolean(KEY_BLUETOOTH_DENIED, false)) {
                prefs.edit().remove(KEY_BLUETOOTH_DENIED).apply()
            }
            return "granted"
        }
        val act = currentActivity
        return if (
            askedBluetooth ||
            prefs.getBoolean(KEY_BLUETOOTH_DENIED, false) ||
            (act != null && ActivityCompat.shouldShowRequestPermissionRationale(act, Manifest.permission.BLUETOOTH_CONNECT))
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
        if (ContextCompat.checkSelfPermission(appContext, Manifest.permission.BLUETOOTH_CONNECT) ==
            PackageManager.PERMISSION_GRANTED
        ) {
            if (prefs.getBoolean(KEY_BLUETOOTH_DENIED, false)) {
                prefs.edit().remove(KEY_BLUETOOTH_DENIED).apply()
            }
            result.success("granted")
            return
        }
        val act = currentActivity
        if (act == null) {
            result.success(bluetoothState())
            return
        }
        askedBluetooth = true
        pendingBluetooth?.success("denied")
        pendingBluetooth = result
        ActivityCompat.requestPermissions(act, arrayOf(Manifest.permission.BLUETOOTH_CONNECT), REQ_BLUETOOTH)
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

    /**
     * Whether Do Not Disturb keeps a call of the phone system from ringing now: the same rule as
     * the ringer's (CallRinger), where only calls from anyone get through, because a caller of a
     * phone system is no starred contact of the phone.
     */
    private fun callsHeldByDoNotDisturb(): Boolean {
        val manager = appContext.getSystemService(NotificationManager::class.java) ?: return false
        return when (manager.currentInterruptionFilter) {
            NotificationManager.INTERRUPTION_FILTER_NONE,
            NotificationManager.INTERRUPTION_FILTER_ALARMS -> true
            NotificationManager.INTERRUPTION_FILTER_PRIORITY -> {
                val policy = try {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                        manager.consolidatedNotificationPolicy
                    } else {
                        manager.notificationPolicy
                    }
                } catch (_: SecurityException) {
                    null
                } ?: return true
                val calls = policy.priorityCategories and NotificationManager.Policy.PRIORITY_CATEGORY_CALLS != 0
                !(calls && policy.priorityCallSenders == NotificationManager.Policy.PRIORITY_SENDERS_ANY)
            }
            else -> false
        }
    }

    /** Opens the phone's Do Not Disturb settings, or its sound settings where there are none. */
    private fun openDoNotDisturbSettings(): Boolean {
        for (action in listOf(ACTION_ZEN_MODE_PRIORITY, ACTION_ZEN_MODE, Settings.ACTION_SOUND_SETTINGS)) {
            try {
                (currentActivity ?: appContext).startActivity(Intent(action).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                return true
            } catch (_: Exception) {
                // The next page.
            }
        }
        return false
    }

    private fun openSettings(): Boolean {
        val intent = Intent(
            Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
            Uri.fromParts("package", appContext.packageName, null)
        ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        return try {
            (currentActivity ?: appContext).startActivity(intent)
            true
        } catch (_: Exception) {
            false
        }
    }

    companion object {
        private const val PREFS_NAME = "org.neopbx.app.permissions"
        private const val ACTION_ZEN_MODE_PRIORITY = "android.settings.ZEN_MODE_PRIORITY_SETTINGS"
        private const val ACTION_ZEN_MODE = "android.settings.ZEN_MODE_SETTINGS"
        private const val KEY_MIC_DENIED = "mic_denied"
        private const val KEY_NOTIFICATIONS_DENIED = "notifications_denied"
        private const val KEY_BLUETOOTH_DENIED = "bluetooth_denied"
        private const val REQ_MIC = 4101
        private const val REQ_NOTIFICATIONS = 4102
        private const val REQ_BLUETOOTH = 4103
    }
}
