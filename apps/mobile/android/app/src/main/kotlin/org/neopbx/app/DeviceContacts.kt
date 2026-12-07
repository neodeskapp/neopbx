package org.neopbx.app

import android.Manifest
import android.app.Activity
import android.content.ContentProviderOperation
import android.content.Intent
import android.content.pm.PackageManager
import android.provider.ContactsContract
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

/**
 * The channel org.neopbx.app/contacts: checks and asks for contacts
 * permission, reads contacts on the device (never uploading them) and saves
 * a new contact when the person asks.
 */
class DeviceContacts(private val activity: Activity) {
    private val executor = Executors.newSingleThreadExecutor()
    private var pendingPermission: MethodChannel.Result? = null
    private var askedBefore = false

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
        ContextCompat.checkSelfPermission(activity, Manifest.permission.READ_CONTACTS) ==
            PackageManager.PERMISSION_GRANTED

    private fun hasWritePermission(): Boolean =
        ContextCompat.checkSelfPermission(activity, Manifest.permission.WRITE_CONTACTS) ==
            PackageManager.PERMISSION_GRANTED

    private fun currentStatus(): String {
        if (hasReadPermission()) return "granted"
        if (askedBefore && !ActivityCompat.shouldShowRequestPermissionRationale(activity, Manifest.permission.READ_CONTACTS)) {
            return "permanently_denied"
        }
        return if (askedBefore) "denied" else "unknown"
    }

    private fun requestReadPermission(result: MethodChannel.Result) {
        if (hasReadPermission()) {
            result.success("granted")
            return
        }
        pendingPermission?.success("denied")
        pendingPermission = result
        askedBefore = true
        ActivityCompat.requestPermissions(
            activity,
            arrayOf(Manifest.permission.READ_CONTACTS, Manifest.permission.WRITE_CONTACTS),
            REQUEST_CODE,
        )
    }

    fun handlePermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray): Boolean {
        if (requestCode != REQUEST_CODE) return false
        val pending = pendingPermission ?: return true
        pendingPermission = null
        val readIndex = permissions.indexOf(Manifest.permission.READ_CONTACTS)
        val granted = readIndex >= 0 && grantResults.getOrNull(readIndex) == PackageManager.PERMISSION_GRANTED
        if (granted) {
            pending.success("granted")
        } else if (!ActivityCompat.shouldShowRequestPermissionRationale(activity, Manifest.permission.READ_CONTACTS)) {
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
                activity.contentResolver.query(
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
                            .getTypeLabel(activity.resources, type, customLabel)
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
                activity.runOnUiThread { result.success(payload) }
            } catch (e: Exception) {
                activity.runOnUiThread { result.error("read_failed", e.message, null) }
            }
        }
    }

    private fun addContact(name: String, number: String, result: MethodChannel.Result) {
        if (hasWritePermission()) {
            executor.execute {
                try {
                    val ops = ArrayList<ContentProviderOperation>()
                    ops.add(
                        ContentProviderOperation.newInsert(ContactsContract.RawContacts.CONTENT_URI)
                            .withValue(ContactsContract.RawContacts.ACCOUNT_TYPE, null)
                            .withValue(ContactsContract.RawContacts.ACCOUNT_NAME, null)
                            .build(),
                    )
                    if (name.isNotEmpty()) {
                        ops.add(
                            ContentProviderOperation.newInsert(ContactsContract.Data.CONTENT_URI)
                                .withValueBackReference(ContactsContract.Data.RAW_CONTACT_ID, 0)
                                .withValue(
                                    ContactsContract.Data.MIMETYPE,
                                    ContactsContract.CommonDataKinds.StructuredName.CONTENT_ITEM_TYPE,
                                )
                                .withValue(ContactsContract.CommonDataKinds.StructuredName.DISPLAY_NAME, name)
                                .build(),
                        )
                    }
                    ops.add(
                        ContentProviderOperation.newInsert(ContactsContract.Data.CONTENT_URI)
                            .withValueBackReference(ContactsContract.Data.RAW_CONTACT_ID, 0)
                            .withValue(
                                ContactsContract.Data.MIMETYPE,
                                ContactsContract.CommonDataKinds.Phone.CONTENT_ITEM_TYPE,
                            )
                            .withValue(ContactsContract.CommonDataKinds.Phone.NUMBER, number)
                            .withValue(
                                ContactsContract.CommonDataKinds.Phone.TYPE,
                                ContactsContract.CommonDataKinds.Phone.TYPE_WORK,
                            )
                            .build(),
                    )
                    activity.contentResolver.applyBatch(ContactsContract.AUTHORITY, ops)
                    activity.runOnUiThread { result.success(true) }
                } catch (e: Exception) {
                    activity.runOnUiThread { openInsertIntent(name, number, result) }
                }
            }
            return
        }
        openInsertIntent(name, number, result)
    }

    private fun openInsertIntent(name: String, number: String, result: MethodChannel.Result) {
        val intent = Intent(ContactsContract.Intents.Insert.ACTION).apply {
            type = ContactsContract.RawContacts.CONTENT_TYPE
            if (name.isNotEmpty()) putExtra(ContactsContract.Intents.Insert.NAME, name)
            putExtra(ContactsContract.Intents.Insert.PHONE, number)
        }
        try {
            activity.startActivity(intent)
            result.success(true)
        } catch (e: Exception) {
            result.error("add_failed", e.message, null)
        }
    }

    fun dispose() {
        executor.shutdownNow()
    }

    private class MutableContact(val id: String, val name: String) {
        val seenNumbers = HashSet<String>()
        val numbers = ArrayList<Map<String, String>>()
    }

    companion object {
        const val CHANNEL = "org.neopbx.app/contacts"
        private const val REQUEST_CODE = 4210
    }
}
