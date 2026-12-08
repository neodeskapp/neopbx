package org.neopbx.app

import android.Manifest
import android.app.Activity
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Handler
import android.os.Looper
import android.provider.ContactsContract
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

/**
 * The channel org.neopbx.app/contacts: checks and asks for contacts read
 * permission, reads contacts on the device (never uploading them) and opens
 * the phone's own add-contact sheet pre-filled with name and number.
 */
class DeviceContacts(context: Context) {
    private val appContext: Context = context.applicationContext
    private val mainHandler = Handler(Looper.getMainLooper())
    private val executor = Executors.newSingleThreadExecutor()
    private var currentActivity: Activity? = null
    private var pendingPermission: MethodChannel.Result? = null
    private var pendingAdd: MethodChannel.Result? = null
    private var askedBefore = false

    fun bindActivity(activity: Activity) {
        currentActivity = activity
    }

    fun unbindActivity(activity: Activity) {
        if (currentActivity === activity) {
            currentActivity = null
            pendingPermission?.success(currentStatus())
            pendingPermission = null
            pendingAdd?.success("cancelled")
            pendingAdd = null
        }
    }

    fun attach(messenger: BinaryMessenger) {
        MethodChannel(messenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "permissionStatus" -> result.success(currentStatus())
                "requestPermission" -> requestReadPermission(result)
                "readAll" -> readAll(result)
                "addContact" -> {
                    val name = call.argument<String>("name")?.trim().orEmpty()
                    val number = call.argument<String>("number")?.trim().orEmpty()
                    if (number.isEmpty()) {
                        result.error("bad_arguments", "number is needed", null)
                    } else {
                        addContact(name, number, result)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun hasReadPermission(): Boolean =
        appContext.checkSelfPermission(Manifest.permission.READ_CONTACTS) == PackageManager.PERMISSION_GRANTED

    private fun currentStatus(): String {
        if (hasReadPermission()) return "granted"
        val act = currentActivity
        if (askedBefore && act != null && !act.shouldShowRequestPermissionRationale(Manifest.permission.READ_CONTACTS)) {
            return "permanently_denied"
        }
        return if (askedBefore) "denied" else "unknown"
    }

    private fun requestReadPermission(result: MethodChannel.Result) {
        if (hasReadPermission()) {
            result.success("granted")
            return
        }
        val act = currentActivity
        if (act == null) {
            result.success(currentStatus())
            return
        }
        pendingPermission?.success("denied")
        pendingPermission = result
        askedBefore = true
        act.requestPermissions(
            arrayOf(Manifest.permission.READ_CONTACTS),
            REQUEST_CODE,
        )
    }

    fun handlePermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray): Boolean {
        if (requestCode != REQUEST_CODE) return false
        val pending = pendingPermission ?: return true
        pendingPermission = null
        val readIndex = permissions.indexOf(Manifest.permission.READ_CONTACTS)
        val granted = readIndex >= 0 && grantResults.getOrNull(readIndex) == PackageManager.PERMISSION_GRANTED
        val act = currentActivity
        if (granted) {
            pending.success("granted")
        } else if (act != null && !act.shouldShowRequestPermissionRationale(Manifest.permission.READ_CONTACTS)) {
            pending.success("permanently_denied")
        } else {
            pending.success("denied")
        }
        return true
    }

    private fun readAll(result: MethodChannel.Result) {
        if (!hasReadPermission()) {
            result.success(emptyList<Map<String, Any>>())
            return
        }
        executor.execute {
            try {
                val contacts = LinkedHashMap<String, MutableContact>()
                val projection = arrayOf(
                    ContactsContract.CommonDataKinds.Phone.CONTACT_ID,
                    ContactsContract.CommonDataKinds.Phone.DISPLAY_NAME_PRIMARY,
                    ContactsContract.CommonDataKinds.Phone.NUMBER,
                    ContactsContract.CommonDataKinds.Phone.TYPE,
                    ContactsContract.CommonDataKinds.Phone.LABEL,
                )
                appContext.contentResolver.query(
                    ContactsContract.CommonDataKinds.Phone.CONTENT_URI,
                    projection,
                    null,
                    null,
                    ContactsContract.CommonDataKinds.Phone.DISPLAY_NAME_PRIMARY + " ASC",
                )?.use { cursor ->
                    val idCol = cursor.getColumnIndex(ContactsContract.CommonDataKinds.Phone.CONTACT_ID)
                    val nameCol = cursor.getColumnIndex(ContactsContract.CommonDataKinds.Phone.DISPLAY_NAME_PRIMARY)
                    val numCol = cursor.getColumnIndex(ContactsContract.CommonDataKinds.Phone.NUMBER)
                    val typeCol = cursor.getColumnIndex(ContactsContract.CommonDataKinds.Phone.TYPE)
                    val labelCol = cursor.getColumnIndex(ContactsContract.CommonDataKinds.Phone.LABEL)
                    while (cursor.moveToNext()) {
                        val id = cursor.getString(idCol) ?: continue
                        val name = cursor.getString(nameCol)?.trim().orEmpty()
                        val number = cursor.getString(numCol)?.trim().orEmpty()
                        if (name.isEmpty() || number.isEmpty()) continue
                        val type = cursor.getInt(typeCol)
                        val customLabel = cursor.getString(labelCol)
                        val label = ContactsContract.CommonDataKinds.Phone
                            .getTypeLabel(appContext.resources, type, customLabel)
                            ?.toString()
                            .orEmpty()
                        val entry = contacts.getOrPut(id) { MutableContact(id, name) }
                        if (entry.seenNumbers.add(number)) {
                            entry.numbers.add(mapOf("number" to number, "label" to label))
                        }
                    }
                }
                val payload = contacts.values.map {
                    mapOf("id" to it.id, "name" to it.name, "numbers" to it.numbers)
                }
                mainHandler.post { result.success(payload) }
            } catch (e: Exception) {
                mainHandler.post { result.error("read_failed", e.message, null) }
            }
        }
    }

    private fun addContact(name: String, number: String, result: MethodChannel.Result) {
        val act = currentActivity
        if (act == null) {
            result.success("unavailable")
            return
        }
        val intent = Intent(ContactsContract.Intents.Insert.ACTION).apply {
            type = ContactsContract.RawContacts.CONTENT_TYPE
            if (name.isNotEmpty()) putExtra(ContactsContract.Intents.Insert.NAME, name)
            putExtra(ContactsContract.Intents.Insert.PHONE, number)
            putExtra("finishActivityOnSaveCompleted", true)
        }
        pendingAdd?.success("cancelled")
        pendingAdd = result
        try {
            @Suppress("DEPRECATION")
            act.startActivityForResult(intent, REQUEST_ADD_CONTACT)
        } catch (_: Exception) {
            pendingAdd = null
            result.success("unavailable")
        }
    }

    fun handleActivityResult(requestCode: Int, resultCode: Int): Boolean {
        if (requestCode != REQUEST_ADD_CONTACT) return false
        val pending = pendingAdd ?: return true
        pendingAdd = null
        pending.success(if (resultCode == Activity.RESULT_OK) "saved" else "cancelled")
        return true
    }

    private class MutableContact(val id: String, val name: String) {
        val seenNumbers = HashSet<String>()
        val numbers = ArrayList<Map<String, String>>()
    }

    companion object {
        const val CHANNEL = "org.neopbx.app/contacts"
        private const val REQUEST_CODE = 4210
        private const val REQUEST_ADD_CONTACT = 4211
    }
}
