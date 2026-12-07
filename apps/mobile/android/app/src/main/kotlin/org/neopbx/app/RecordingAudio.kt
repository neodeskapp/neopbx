package org.neopbx.app

import android.content.Context
import android.media.AudioAttributes
import android.media.AudioDeviceInfo
import android.media.AudioManager
import android.media.MediaPlayer
import android.os.Build
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File

/**
 * The channel org.neopbx.app/recording_audio: plays WAV bytes of a call
 * recording through the earpiece or speaker with scrubbing. Temporary files
 * live in the cache folder and are removed on stop or teardown.
 */
class RecordingAudio(private val context: Context) {
    private var player: MediaPlayer? = null
    private var tempFile: File? = null
    private var useSpeaker: Boolean = false
    private val audioManager: AudioManager
        get() = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager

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
                    applyRoute(speaker)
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
            val file = File.createTempFile("neopbx_rec_", ".wav", context.cacheDir)
            file.writeBytes(bytes)
            tempFile = file
            applyRoute(speaker)
            val mp = MediaPlayer().apply {
                setAudioAttributes(buildAttributes(speaker))
                setDataSource(file.absolutePath)
                prepare()
            }
            player = mp
            result.success(mapOf("durationMs" to mp.duration))
        } catch (e: Exception) {
            releasePlayer()
            result.error("load_failed", e.message, null)
        }
    }

    private fun buildAttributes(speaker: Boolean): AudioAttributes =
        AudioAttributes.Builder()
            .setUsage(
                if (speaker) AudioAttributes.USAGE_MEDIA else AudioAttributes.USAGE_VOICE_COMMUNICATION,
            )
            .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
            .build()

    @Suppress("DEPRECATION")
    private fun applyRoute(speaker: Boolean) {
        val am = audioManager
        am.mode = if (speaker) AudioManager.MODE_NORMAL else AudioManager.MODE_IN_COMMUNICATION
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            val wantedType = if (speaker) AudioDeviceInfo.TYPE_BUILTIN_SPEAKER else AudioDeviceInfo.TYPE_BUILTIN_EARPIECE
            val target = am.availableCommunicationDevices.firstOrNull { it.type == wantedType }
            if (target != null) {
                am.setCommunicationDevice(target)
            } else if (speaker) {
                am.clearCommunicationDevice()
            }
        } else {
            am.isSpeakerphoneOn = speaker
        }
    }

    @Suppress("DEPRECATION")
    private fun resetRoute() {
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
            tempFile?.delete()
        } catch (_: Exception) {
        }
        tempFile = null
        resetRoute()
    }

    companion object {
        const val CHANNEL = "org.neopbx.app/recording_audio"
    }
}
