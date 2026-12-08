package org.neopbx.app

import android.app.Activity
import android.content.Intent
import androidx.core.content.FileProvider
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File

/**
 * The channel org.neopbx.app/diagnostics: writes a redacted diagnostics text
 * file into cache/diagnostics and opens Android's share chooser.
 */
class Diagnostics(private val activity: Activity) {
    private var channel: MethodChannel? = null

    fun attach(messenger: BinaryMessenger) {
        val ch = MethodChannel(messenger, "org.neopbx.app/diagnostics")
        channel = ch
        ch.setMethodCallHandler { call, result ->
            if (call.method != "export") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            val rawName = call.argument<String>("filename") ?: "neopbx-diagnostics.txt"
            val content = call.argument<String>("content") ?: ""
            val safeName = rawName.replace(Regex("[^A-Za-z0-9._-]"), "_")
            try {
                val dir = File(activity.cacheDir, "diagnostics")
                dir.mkdirs()
                dir.listFiles()?.forEach { existing ->
                    if (existing.isFile && existing.name.startsWith("neopbx-diagnostics")) {
                        existing.delete()
                    }
                }
                val file = File(dir, safeName)
                file.writeText(content, Charsets.UTF_8)
                val uri = FileProvider.getUriForFile(activity, "${activity.packageName}.fileprovider", file)
                val share = Intent(Intent.ACTION_SEND).apply {
                    type = "text/plain"
                    putExtra(Intent.EXTRA_STREAM, uri)
                    addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                }
                activity.startActivity(Intent.createChooser(share, null))
                result.success(file.absolutePath)
            } catch (e: Exception) {
                result.error("export_failed", e.message, null)
            }
        }
    }

    fun detach() {
        channel?.setMethodCallHandler(null)
        channel = null
    }
}
