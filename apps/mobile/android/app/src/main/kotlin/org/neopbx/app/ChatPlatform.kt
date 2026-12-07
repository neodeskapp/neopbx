package org.neopbx.app

import android.app.Activity
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.provider.MediaStore
import android.provider.OpenableColumns
import android.webkit.MimeTypeMap
import androidx.core.content.FileProvider
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.UUID

/**
 * The channel org.neopbx.app/chat_platform: links in the system browser,
 * file and photo pickers, camera capture, open/save for received files and
 * the private cache directory for per-system chat caches.
 */
class ChatPlatform(private val activity: Activity) {
    private var pendingResult: MethodChannel.Result? = null
    private var pendingRequestCode: Int = 0
    private var pendingCameraFile: File? = null
    private var pendingSaveSource: File? = null

    fun attach(messenger: BinaryMessenger) {
        MethodChannel(messenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "openUrl" -> {
                    val raw = call.argument<String>("url")
                    if (raw.isNullOrBlank()) {
                        result.success(false)
                        return@setMethodCallHandler
                    }
                    val uri = Uri.parse(raw)
                    val scheme = uri.scheme?.lowercase()
                    if ((scheme != "http" && scheme != "https") || uri.host.isNullOrBlank()) {
                        result.success(false)
                        return@setMethodCallHandler
                    }
                    val intent = Intent(Intent.ACTION_VIEW, uri).apply {
                        addCategory(Intent.CATEGORY_BROWSABLE)
                    }
                    try {
                        activity.startActivity(intent)
                        result.success(true)
                    } catch (_: Exception) {
                        result.success(false)
                    }
                }

                "cacheDir" -> {
                    val dir = File(activity.cacheDir, "neopbx_chat")
                    dir.mkdirs()
                    result.success(dir.absolutePath)
                }

                "persistentDir" -> {
                    val dir = File(activity.noBackupFilesDir, "neopbx_chat")
                    dir.mkdirs()
                    result.success(dir.absolutePath)
                }

                "pickFiles" -> {
                    startPending(REQ_PICK_FILES, result)
                    val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                        addCategory(Intent.CATEGORY_OPENABLE)
                        type = "*/*"
                        putExtra(Intent.EXTRA_ALLOW_MULTIPLE, true)
                    }
                    launch(intent, REQ_PICK_FILES, emptyList<Map<String, Any>>())
                }

                "pickPhoto" -> {
                    startPending(REQ_PICK_PHOTO, result)
                    val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                        addCategory(Intent.CATEGORY_OPENABLE)
                        type = "image/*"
                    }
                    launch(intent, REQ_PICK_PHOTO, null)
                }

                "takePhoto" -> {
                    if (!activity.packageManager.hasSystemFeature(PackageManager.FEATURE_CAMERA_ANY)) {
                        result.error("camera_unavailable", "Camera not available", null)
                        return@setMethodCallHandler
                    }
                    val dir = File(activity.cacheDir, "chat_picked").apply { mkdirs() }
                    val file = File(dir, "photo_${System.currentTimeMillis()}_${UUID.randomUUID()}.jpg")
                    val uri = FileProvider.getUriForFile(activity, "${activity.packageName}.fileprovider", file)
                    val intent = Intent(MediaStore.ACTION_IMAGE_CAPTURE).apply {
                        putExtra(MediaStore.EXTRA_OUTPUT, uri)
                        addFlags(Intent.FLAG_GRANT_WRITE_URI_PERMISSION or Intent.FLAG_GRANT_READ_URI_PERMISSION)
                    }
                    if (intent.resolveActivity(activity.packageManager) == null) {
                        result.error("camera_unavailable", "Camera not available", null)
                        return@setMethodCallHandler
                    }
                    pendingCameraFile = file
                    startPending(REQ_TAKE_PHOTO, result)
                    try {
                        @Suppress("DEPRECATION")
                        activity.startActivityForResult(intent, REQ_TAKE_PHOTO)
                    } catch (e: Exception) {
                        clearPending()
                        result.error("camera_unavailable", e.message, null)
                    }
                }

                "openFile" -> {
                    val path = call.argument<String>("path")
                    val mimeType = call.argument<String>("mimeType") ?: "*/*"
                    val fileName = call.argument<String>("fileName") ?: ""
                    if (path.isNullOrBlank()) {
                        result.success(false)
                        return@setMethodCallHandler
                    }
                    val file = File(path)
                    if (!file.exists() || !isSafeToOpen(fileName.ifEmpty { file.name }, mimeType)) {
                        result.success(false)
                        return@setMethodCallHandler
                    }
                    try {
                        val uri = FileProvider.getUriForFile(activity, "${activity.packageName}.fileprovider", file)
                        val intent = Intent(Intent.ACTION_VIEW).apply {
                            setDataAndType(uri, mimeType)
                            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                        }
                        activity.startActivity(Intent.createChooser(intent, null))
                        result.success(true)
                    } catch (_: Exception) {
                        result.success(false)
                    }
                }

                "deleteTempFile" -> {
                    val path = call.argument<String>("path")
                    if (!path.isNullOrBlank()) {
                        deleteTempFile(path)
                    }
                    result.success(null)
                }

                "clearTempFiles" -> {
                    clearTempFiles()
                    result.success(null)
                }

                "saveFile" -> {
                    val path = call.argument<String>("path")
                    val mimeType = call.argument<String>("mimeType") ?: "application/octet-stream"
                    val fileName = call.argument<String>("fileName") ?: "file"
                    if (path.isNullOrBlank()) {
                        result.success(false)
                        return@setMethodCallHandler
                    }
                    val source = File(path)
                    if (!source.exists()) {
                        result.success(false)
                        return@setMethodCallHandler
                    }
                    pendingSaveSource = source
                    startPending(REQ_SAVE_FILE, result)
                    val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                        addCategory(Intent.CATEGORY_OPENABLE)
                        type = mimeType
                        putExtra(Intent.EXTRA_TITLE, fileName)
                    }
                    launch(intent, REQ_SAVE_FILE, false)
                }

                else -> result.notImplemented()
            }
        }
    }

    fun handleActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (pendingResult == null || requestCode != pendingRequestCode) return false
        val callback = pendingResult
        val cameraFile = pendingCameraFile
        val saveSource = pendingSaveSource
        clearPending()

        when (requestCode) {
            REQ_PICK_FILES -> {
                if (resultCode != Activity.RESULT_OK || data == null) {
                    callback?.success(emptyList<Map<String, Any>>())
                    return true
                }
                val uris = mutableListOf<Uri>()
                val clip = data.clipData
                if (clip != null) {
                    for (i in 0 until clip.itemCount) {
                        clip.getItemAt(i)?.uri?.let(uris::add)
                    }
                } else {
                    data.data?.let(uris::add)
                }
                callback?.success(uris.mapNotNull(::copyUriToCache))
                return true
            }

            REQ_PICK_PHOTO -> {
                val uri = data?.data
                if (resultCode != Activity.RESULT_OK || uri == null) {
                    callback?.success(null)
                    return true
                }
                Thread {
                    val stripped = try {
                        PhotoMetadataStripper.stripUriToCache(activity, uri)
                    } catch (_: Throwable) {
                        null
                    }
                    activity.runOnUiThread {
                        if (stripped != null) {
                            callback?.success(stripped)
                        } else {
                            callback?.error("photo_unsupported", "Photo metadata could not be removed", null)
                        }
                    }
                }.start()
                return true
            }

            REQ_TAKE_PHOTO -> {
                if (resultCode != Activity.RESULT_OK || cameraFile == null || !cameraFile.exists() || cameraFile.length() == 0L) {
                    cameraFile?.delete()
                    callback?.success(null)
                    return true
                }
                Thread {
                    val stripped = try {
                        PhotoMetadataStripper.stripFileToCache(activity, cameraFile, cameraFile.name, "image/jpeg")
                    } catch (_: Throwable) {
                        null
                    } finally {
                        cameraFile.delete()
                    }
                    activity.runOnUiThread {
                        if (stripped != null) {
                            callback?.success(stripped)
                        } else {
                            callback?.error("photo_unsupported", "Photo metadata could not be removed", null)
                        }
                    }
                }.start()
                return true
            }

            REQ_SAVE_FILE -> {
                val destUri = data?.data
                if (resultCode != Activity.RESULT_OK || destUri == null || saveSource == null) {
                    callback?.success(false)
                    return true
                }
                try {
                    activity.contentResolver.openOutputStream(destUri)?.use { out ->
                        saveSource.inputStream().use { input -> input.copyTo(out) }
                    }
                    callback?.success(true)
                } catch (_: Exception) {
                    callback?.success(false)
                }
                return true
            }
        }
        return false
    }

    private fun startPending(code: Int, result: MethodChannel.Result) {
        pendingResult?.success(null)
        pendingResult = result
        pendingRequestCode = code
    }

    private fun clearPending() {
        pendingResult = null
        pendingRequestCode = 0
        pendingCameraFile = null
        pendingSaveSource = null
    }

    private fun launch(intent: Intent, code: Int, fallback: Any?) {
        try {
            @Suppress("DEPRECATION")
            activity.startActivityForResult(intent, code)
        } catch (_: Exception) {
            val callback = pendingResult
            clearPending()
            callback?.success(fallback)
        }
    }

    private fun copyUriToCache(uri: Uri): Map<String, Any>? {
        val resolver = activity.contentResolver
        var name = "file"
        resolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)?.use { cursor ->
            if (cursor.moveToFirst()) {
                val idx = cursor.getColumnIndex(OpenableColumns.DISPLAY_NAME)
                if (idx >= 0) {
                    val value = cursor.getString(idx)
                    if (!value.isNullOrBlank()) name = value
                }
            }
        }
        val mime = resolver.getType(uri)
            ?: MimeTypeMap.getSingleton().getMimeTypeFromExtension(name.substringAfterLast('.', "").lowercase())
            ?: "application/octet-stream"
        val dir = File(activity.cacheDir, "chat_picked").apply { mkdirs() }
        val safe = name.replace(Regex("[^A-Za-z0-9._-]"), "_")
        val dest = File(dir, "${UUID.randomUUID()}_$safe")
        return try {
            resolver.openInputStream(uri)?.use { input ->
                dest.outputStream().use { out -> input.copyTo(out) }
            } ?: return null
            mapOf(
                "path" to dest.absolutePath,
                "name" to name,
                "mimeType" to mime,
                "sizeBytes" to dest.length(),
            )
        } catch (_: Exception) {
            dest.delete()
            null
        }
    }

    private fun deleteTempFile(path: String) {
        try {
            val dir = File(activity.cacheDir, "chat_picked").canonicalFile
            val target = File(path).canonicalFile
            if (target.parentFile == dir && target.isFile) {
                target.delete()
            }
        } catch (_: Exception) {
            // Best-effort cleanup.
        }
    }

    private fun clearTempFiles() {
        try {
            val dir = File(activity.cacheDir, "chat_picked")
            if (dir.exists()) {
                dir.deleteRecursively()
            }
        } catch (_: Exception) {
            // Best-effort cleanup.
        }
    }

    companion object {
        private const val CHANNEL = "org.neopbx.app/chat_platform"
        private const val REQ_PICK_FILES = 4101
        private const val REQ_PICK_PHOTO = 4102
        private const val REQ_TAKE_PHOTO = 4103
        private const val REQ_SAVE_FILE = 4104

        private val BLOCKED_OPEN_EXT = setOf(
            "apk", "aab", "dex", "jar", "html", "htm", "xhtml", "svg", "svgz",
            "mobileconfig", "exe", "msi", "bat", "cmd", "com", "scr", "ps1", "vbs", "js", "mjs", "sh",
        )
        private val BLOCKED_OPEN_MIME = setOf(
            "application/vnd.android.package-archive",
            "text/html",
            "application/xhtml+xml",
            "image/svg+xml",
            "application/x-apple-aspen-config",
            "text/javascript",
            "application/javascript",
            "application/x-msdownload",
            "application/x-sh",
        )

        private fun isSafeToOpen(fileName: String, mimeType: String): Boolean {
            val cleanName = fileName.trim().trimEnd('.', ' ')
            val ext = cleanName.substringAfterLast('.', "").lowercase()
            if (ext in BLOCKED_OPEN_EXT) return false
            val cleanMime = mimeType.substringBefore(';').trim().lowercase()
            if (cleanMime in BLOCKED_OPEN_MIME) return false
            return true
        }
    }
}
