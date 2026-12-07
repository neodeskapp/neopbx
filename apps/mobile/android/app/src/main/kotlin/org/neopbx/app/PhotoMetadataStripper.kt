package org.neopbx.app

import android.content.Context
import android.graphics.Bitmap
import android.graphics.ImageDecoder
import android.net.Uri
import android.provider.OpenableColumns
import android.webkit.MimeTypeMap
import java.io.ByteArrayOutputStream
import java.io.File
import java.io.IOException
import java.io.InputStream
import java.util.UUID
import kotlin.math.max
import kotlin.math.roundToInt

/**
 * Strips location and non-display metadata from chat photos before upload.
 *
 * Photos are decoded via Android's ImageDecoder (API 28+, which applies EXIF
 * orientation into the pixel buffer) and re-encoded as clean JPEG or PNG so
 * GPS coordinates, EXIF camera/device/serial tags, MakerNotes, XMP, IPTC,
 * comments and embedded thumbnails cannot leave the device. Animated GIFs keep
 * their frames and loop extensions while dropping comment and XMP blocks.
 */
object PhotoMetadataStripper {
    private const val MAX_GIF_BYTES = 64 * 1024 * 1024
    private const val MAX_SOURCE_DIMENSION = 32768
    private const val MAX_TARGET_DIMENSION = 8192

    fun stripUriToCache(context: Context, uri: Uri): Map<String, Any>? {
        return try {
            val resolver = context.contentResolver
            var originalName = "photo.jpg"
            try {
                resolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)?.use { cursor ->
                    if (cursor.moveToFirst()) {
                        val idx = cursor.getColumnIndex(OpenableColumns.DISPLAY_NAME)
                        if (idx >= 0) {
                            val value = cursor.getString(idx)
                            if (!value.isNullOrBlank()) originalName = value
                        }
                    }
                }
            } catch (_: Throwable) {
                // Keep fallback file name when a ContentProvider refuses metadata queries.
            }
            val mime = (
                try {
                    resolver.getType(uri)
                } catch (_: Throwable) {
                    null
                }
                    ?: MimeTypeMap.getSingleton()
                        .getMimeTypeFromExtension(originalName.substringAfterLast('.', "").lowercase())
                    ?: "image/jpeg"
                ).substringBefore(';').trim().lowercase()

            if (mime == "image/gif" || originalName.endsWith(".gif", ignoreCase = true)) {
                val raw = try {
                    resolver.openInputStream(uri)?.use { readBoundedBytes(it, MAX_GIF_BYTES) }
                } catch (_: Throwable) {
                    null
                }
                if (raw != null) {
                    val cleanGif = stripGifMetadata(raw)
                    if (cleanGif != null) {
                        return writeTempPhoto(context, cleanGif, replaceExtension(originalName, "gif"), "image/gif")
                    }
                }
            }

            val source = ImageDecoder.createSource(resolver, uri)
            reencodeSourceToCache(context, source, originalName, mime)
        } catch (_: Throwable) {
            null
        }
    }

    fun stripFileToCache(context: Context, file: File, originalName: String, mimeType: String): Map<String, Any>? {
        return try {
            val mime = mimeType.substringBefore(';').trim().lowercase()
            if (mime == "image/gif" || originalName.endsWith(".gif", ignoreCase = true)) {
                val raw = if (file.length() in 1..MAX_GIF_BYTES.toLong()) {
                    try {
                        file.inputStream().use { readBoundedBytes(it, MAX_GIF_BYTES) }
                    } catch (_: Throwable) {
                        null
                    }
                } else {
                    null
                }
                if (raw != null) {
                    val cleanGif = stripGifMetadata(raw)
                    if (cleanGif != null) {
                        return writeTempPhoto(context, cleanGif, replaceExtension(originalName, "gif"), "image/gif")
                    }
                }
            }

            val source = ImageDecoder.createSource(file)
            reencodeSourceToCache(context, source, originalName, mime)
        } catch (_: Throwable) {
            null
        }
    }

    private fun readBoundedBytes(input: InputStream, maxBytes: Int): ByteArray? {
        val out = ByteArrayOutputStream()
        val buf = ByteArray(16 * 1024)
        var total = 0
        while (true) {
            val n = input.read(buf)
            if (n < 0) break
            total += n
            if (total > maxBytes) return null
            out.write(buf, 0, n)
        }
        return out.toByteArray()
    }

    private fun reencodeSourceToCache(
        context: Context,
        source: ImageDecoder.Source,
        originalName: String,
        mime: String,
    ): Map<String, Any>? {
        var bitmap: Bitmap? = null
        return try {
            bitmap = ImageDecoder.decodeBitmap(source) { decoder, info, _ ->
                val width = info.size.width
                val height = info.size.height
                if (width <= 0 || height <= 0 || width > MAX_SOURCE_DIMENSION || height > MAX_SOURCE_DIMENSION) {
                    throw IOException("Unsupported image dimensions")
                }
                val longest = max(width, height)
                if (longest > MAX_TARGET_DIMENSION) {
                    val scale = MAX_TARGET_DIMENSION.toDouble() / longest.toDouble()
                    val targetW = max(1, (width * scale).roundToInt())
                    val targetH = max(1, (height * scale).roundToInt())
                    decoder.setTargetSize(targetW, targetH)
                }
                decoder.allocator = ImageDecoder.ALLOCATOR_SOFTWARE
                decoder.isMutableRequired = false
            }
            val keepPng = mime == "image/png" || (mime == "image/webp" && bitmap.hasAlpha())
            val format = if (keepPng) Bitmap.CompressFormat.PNG else Bitmap.CompressFormat.JPEG
            val quality = if (keepPng) 100 else 92
            val outMime = if (keepPng) "image/png" else "image/jpeg"
            val outExt = if (keepPng) "png" else "jpg"
            val outName = replaceExtension(originalName, outExt)
            val bytes = ByteArrayOutputStream().use { buffer ->
                if (!bitmap.compress(format, quality, buffer)) {
                    return null
                }
                buffer.toByteArray()
            }
            writeTempPhoto(context, bytes, outName, outMime)
        } catch (_: Throwable) {
            null
        } finally {
            bitmap?.recycle()
        }
    }

    private fun writeTempPhoto(
        context: Context,
        bytes: ByteArray,
        displayName: String,
        mimeType: String,
    ): Map<String, Any>? {
        val dir = File(context.cacheDir, "chat_picked").apply { mkdirs() }
        val safe = displayName.replace(Regex("[^A-Za-z0-9._-]"), "_")
        val cleanSafe = if (safe.isEmpty() || safe == "." || safe == "..") "photo.jpg" else safe
        val dest = File(dir, "${UUID.randomUUID()}_$cleanSafe")
        return try {
            dest.outputStream().use { out -> out.write(bytes) }
            mapOf(
                "path" to dest.absolutePath,
                "name" to displayName,
                "mimeType" to mimeType,
                "sizeBytes" to dest.length(),
            )
        } catch (_: Exception) {
            dest.delete()
            null
        }
    }

    private fun replaceExtension(name: String, ext: String): String {
        val clean = name.trim().ifEmpty { "photo" }
        val dot = clean.lastIndexOf('.')
        val stem = if (dot > 0) clean.substring(0, dot) else clean
        return "$stem.$ext"
    }

    private fun stripGifMetadata(bytes: ByteArray): ByteArray? {
        if (bytes.size < 13) return null
        val header = String(bytes, 0, 6, Charsets.US_ASCII)
        if (header != "GIF87a" && header != "GIF89a") return null

        val out = ByteArrayOutputStream(bytes.size)
        val packed = bytes[10].toInt() and 0xFF
        var pos = 13
        if ((packed and 0x80) != 0) {
            val gctSize = 3 * (1 shl ((packed and 0x07) + 1))
            if (pos + gctSize > bytes.size) return null
            pos += gctSize
        }
        out.write(bytes, 0, pos)

        var sawImage = false
        var sawTrailer = false

        fun skipSubBlocks(start: Int): Int {
            var cursor = start
            while (cursor < bytes.size) {
                val len = bytes[cursor++].toInt() and 0xFF
                if (len == 0) return cursor
                if (cursor + len > bytes.size) return -1
                cursor += len
            }
            return -1
        }

        while (pos < bytes.size) {
            val introducer = bytes[pos].toInt() and 0xFF
            when (introducer) {
                0x3B -> {
                    out.write(0x3B)
                    sawTrailer = true
                    break
                }

                0x2C -> {
                    if (pos + 10 > bytes.size) return null
                    val blockStart = pos
                    val imgPacked = bytes[pos + 9].toInt() and 0xFF
                    pos += 10
                    if ((imgPacked and 0x80) != 0) {
                        val lctSize = 3 * (1 shl ((imgPacked and 0x07) + 1))
                        if (pos + lctSize > bytes.size) return null
                        pos += lctSize
                    }
                    if (pos >= bytes.size) return null
                    pos++ // LZW minimum code size
                    pos = skipSubBlocks(pos)
                    if (pos < 0) return null
                    out.write(bytes, blockStart, pos - blockStart)
                    sawImage = true
                }

                0x21 -> {
                    if (pos + 2 > bytes.size) return null
                    val blockStart = pos
                    val label = bytes[pos + 1].toInt() and 0xFF
                    pos += 2
                    when (label) {
                        0xF9 -> {
                            pos = skipSubBlocks(pos)
                            if (pos < 0) return null
                            out.write(bytes, blockStart, pos - blockStart)
                        }

                        0xFF -> {
                            var keep = false
                            if (pos < bytes.size && (bytes[pos].toInt() and 0xFF) == 11 && pos + 12 <= bytes.size) {
                                val appId = String(bytes, pos + 1, 11, Charsets.US_ASCII)
                                keep = appId == "NETSCAPE2.0" || appId == "ANIMEXTS1.0"
                            }
                            pos = skipSubBlocks(pos)
                            if (pos < 0) return null
                            if (keep) {
                                out.write(bytes, blockStart, pos - blockStart)
                            }
                        }

                        else -> {
                            pos = skipSubBlocks(pos)
                            if (pos < 0) return null
                        }
                    }
                }

                else -> return null
            }
        }
        return if (sawImage && sawTrailer) out.toByteArray() else null
    }
}
