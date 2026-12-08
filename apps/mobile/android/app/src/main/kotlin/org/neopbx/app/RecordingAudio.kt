package org.neopbx.app

import android.content.Context
import android.media.AudioAttributes
import android.media.AudioDeviceInfo
import android.media.AudioManager
import android.media.MediaDataSource
import android.media.MediaPlayer
import android.os.Build
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * The channel org.neopbx.app/recording_audio: plays WAV bytes of a call
 * recording from memory through the earpiece or speaker with scrubbing,
 * without writing audio files to disk.
 */
class RecordingAudio(private val context: Context) {
    private var player: MediaPlayer? = null
    private var dataSource: ByteArrayDataSource? = null
    private var useSpeaker: Boolean = false
    private var routeActive: Boolean = false
    private val audioManager: AudioManager
        get() = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager

    init {
        // Remove any leftover cache files from older builds.
        try {
            context.cacheDir
                .listFiles()
                ?.filter { it.name.startsWith("neopbx_rec_") && it.name.endsWith(".wav") }
                ?.forEach { it.delete() }
        } catch (_: Exception) {
        }
    }

    fun attach(messenger: BinaryMessenger) {
        MethodChannel(messenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "load" -> {
                    val bytes = call.argument<ByteArray>("bytes")
                    val speaker = call.argument<Boolean>("speaker") ?: useSpeaker
                    if (bytes == null || bytes.isEmpty()) {
                        result.error("bad_arguments", "audio bytes are needed", null)
                    } else {
                        load(bytes, speaker, result)
                    }
                }
                "play" -> {
                    applyRoute(useSpeaker)
                    try {
                        player?.start()
                        result.success(null)
                    } catch (e: Exception) {
                        result.error("play_failed", e.message, null)
                    }
                }
                "pause" -> {
                    try {
                        if (player?.isPlaying == true) player?.pause()
                        resetRoute()
                        result.success(null)
                    } catch (e: Exception) {
                        result.error("pause_failed", e.message, null)
                    }
                }
                "seek" -> {
                    val pos = call.argument<Int>("positionMs") ?: 0
                    try {
                        player?.seekTo(pos.coerceAtLeast(0))
                        result.success(null)
                    } catch (e: Exception) {
                        result.error("seek_failed", e.message, null)
                    }
                }
                "setRoute" -> {
                    val speaker = call.argument<Boolean>("speaker") ?: false
                    useSpeaker = speaker
                    if (player?.isPlaying == true) {
                        applyRoute(speaker)
                    }
                    result.success(null)
                }
                "position" -> {
                    val p = player
                    if (p == null) {
                        result.success(mapOf("positionMs" to 0, "durationMs" to 0, "playing" to false))
                    } else {
                        result.success(
                            mapOf(
                                "positionMs" to p.currentPosition,
                                "durationMs" to p.duration,
                                "playing" to p.isPlaying,
                            ),
                        )
                    }
                }
                "stop" -> {
                    releasePlayer()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun load(bytes: ByteArray, speaker: Boolean, result: MethodChannel.Result) {
        releasePlayer()
        useSpeaker = speaker
        try {
            val source = ByteArrayDataSource(bytes.copyOf())
            dataSource = source
            val mp = MediaPlayer().apply {
                setAudioAttributes(buildAttributes())
                setDataSource(source)
                setOnCompletionListener { resetRoute() }
                prepare()
            }
            player = mp
            result.success(mapOf("durationMs" to mp.duration))
        } catch (e: Exception) {
            releasePlayer()
            result.error("load_failed", e.message, null)
        }
    }

    private fun buildAttributes(): AudioAttributes =
        AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_VOICE_COMMUNICATION)
            .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
            .build()

    @Suppress("DEPRECATION")
    private fun applyRoute(speaker: Boolean) {
        routeActive = true
        val am = audioManager
        am.mode = AudioManager.MODE_IN_COMMUNICATION
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            val devices = am.availableCommunicationDevices
            val target = if (speaker) {
                devices.firstOrNull { it.type == AudioDeviceInfo.TYPE_BUILTIN_SPEAKER }
            } else {
                devices.firstOrNull {
                    it.type == AudioDeviceInfo.TYPE_BLE_HEADSET ||
                        it.type == AudioDeviceInfo.TYPE_BLUETOOTH_SCO ||
                        it.type == AudioDeviceInfo.TYPE_WIRED_HEADSET ||
                        it.type == AudioDeviceInfo.TYPE_WIRED_HEADPHONES ||
                        it.type == AudioDeviceInfo.TYPE_USB_HEADSET
                } ?: devices.firstOrNull { it.type == AudioDeviceInfo.TYPE_BUILTIN_EARPIECE }
            }
            if (target != null) {
                am.setCommunicationDevice(target)
            } else {
                am.clearCommunicationDevice()
            }
        } else {
            am.isSpeakerphoneOn = speaker
        }
    }

    @Suppress("DEPRECATION")
    private fun resetRoute() {
        if (!routeActive) return
        routeActive = false
        val am = audioManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            am.clearCommunicationDevice()
        } else {
            am.isSpeakerphoneOn = false
        }
        am.mode = AudioManager.MODE_NORMAL
    }

    fun releasePlayer() {
        try {
            player?.stop()
        } catch (_: Exception) {
        }
        try {
            player?.release()
        } catch (_: Exception) {
        }
        player = null
        try {
            dataSource?.close()
        } catch (_: Exception) {
        }
        dataSource = null
        resetRoute()
    }

    private class ByteArrayDataSource(private var data: ByteArray?) : MediaDataSource() {
        override fun readAt(position: Long, buffer: ByteArray, offset: Int, size: Int): Int {
            val src = data ?: return -1
            if (size == 0) return 0
            if (position < 0 || position >= src.size) return -1
            val available = (src.size - position).toInt()
            val toRead = minOf(size, available)
            System.arraycopy(src, position.toInt(), buffer, offset, toRead)
            return toRead
        }

        override fun getSize(): Long = data?.size?.toLong() ?: -1L

        override fun close() {
            data?.fill(0)
            data = null
        }
    }

    companion object {
        const val CHANNEL = "org.neopbx.app/recording_audio"
    }
}
