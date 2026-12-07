package org.neopbx.telecom

import android.content.Context
import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioManager
import android.media.AudioTrack
import android.media.ToneGenerator
import android.provider.Settings
import kotlin.math.PI
import kotlin.math.roundToInt
import kotlin.math.sin

/** The tones of a call the phone plays itself (ITU-T E.180, the values used in Germany). */
enum class CallTone {
    /** The other side rings: 425 Hz, 1 s on, 4 s off. */
    RINGBACK,

    /** The other side is busy: 425 Hz, 480 ms on, 480 ms off. */
    BUSY,

    /** A second call waits: 425 Hz, 200 ms on, 200 ms off, 200 ms on, 5 s off. */
    CALL_WAITING,

    /** The call ended: three short 425 Hz beeps, once. */
    ENDED,
    ;

    /** The tone's cadence as on and off times in milliseconds. */
    val cadenceMs: IntArray
        get() = when (this) {
            RINGBACK -> intArrayOf(1000, 4000)
            BUSY -> intArrayOf(480, 480)
            CALL_WAITING -> intArrayOf(200, 200, 200, 5000)
            ENDED -> intArrayOf(160, 120, 160, 120, 160, 280)
        }

    val loops: Boolean
        get() = this != ENDED

    companion object {
        const val FREQUENCY_HZ = 425.0
        // 48 kHz: the output rate of phones and the emulator, so no resampling bends the tone.
        const val SAMPLE_RATE = 48000

        fun fromName(name: String): CallTone? = values().firstOrNull { it.name.equals(name, ignoreCase = true) }

        /** One period of [tone] as 16-bit mono PCM at [SAMPLE_RATE]. */
        fun pcm(tone: CallTone, amplitude: Double = 0.2): ShortArray {
            val cadence = tone.cadenceMs
            val total = cadence.sum() * SAMPLE_RATE / 1000
            val out = ShortArray(total)
            var index = 0
            var on = true
            val fade = SAMPLE_RATE / 200 // 5 ms edges, no clicks
            for (ms in cadence) {
                val n = ms * SAMPLE_RATE / 1000
                for (i in 0 until n) {
                    if (on) {
                        val edge = minOf(1.0, minOf(i, n - 1 - i).toDouble() / fade)
                        val t = (index + i).toDouble() / SAMPLE_RATE
                        out[index + i] = (amplitude * edge * sin(2 * PI * FREQUENCY_HZ * t) * Short.MAX_VALUE)
                            .roundToInt().toShort()
                    }
                }
                index += n
                on = !on
            }
            return out
        }
    }
}

/**
 * Plays [CallTone]s on the call's own stream (voice communication), so they come out where the
 * call's audio comes out (earpiece, speaker or headset) at the call's volume. A tone on the media
 * stream during a call goes elsewhere or is held back by the phone.
 */
class AndroidCallTonePlayer(context: Context) : CallTonePort {
    private val appContext = context.applicationContext
    private val lock = Any()
    private var dtmfGenerator: ToneGenerator? = null
    private var track: AudioTrack? = null
    private var playing: CallTone? = null

    override fun play(tone: CallTone) {
        synchronized(lock) {
            if (playing == tone && tone.loops) return
            stopLocked()
            val samples = CallTone.pcm(tone)
            try {
                val audioTrack = AudioTrack.Builder()
                    .setAudioAttributes(
                        AudioAttributes.Builder()
                            .setUsage(AudioAttributes.USAGE_VOICE_COMMUNICATION)
                            .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
                            .build(),
                    )
                    .setAudioFormat(
                        AudioFormat.Builder()
                            .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                            .setSampleRate(CallTone.SAMPLE_RATE)
                            .setChannelMask(AudioFormat.CHANNEL_OUT_MONO)
                            .build(),
                    )
                    .setTransferMode(AudioTrack.MODE_STATIC)
                    .setBufferSizeInBytes(samples.size * 2)
                    .build()
                audioTrack.write(samples, 0, samples.size)
                if (tone.loops) {
                    audioTrack.setLoopPoints(0, samples.size, -1)
                }
                audioTrack.play()
                track = audioTrack
                playing = tone
                CallDiagnostics.record("tone_play", "tone=${tone.name.lowercase()}")
            } catch (error: RuntimeException) {
                CallDiagnostics.record("tone_failed", "tone=${tone.name.lowercase()} ${error.javaClass.simpleName}")
            }
        }
    }

    override fun stop() {
        synchronized(lock) { stopLocked() }
    }

    /**
     * The tone of a key pressed on the in-call keypad, in the call's audio, when the phone's
     * "Dial pad tones" setting is on (as the phone's own dialer does).
     */
    override fun playDtmf(key: Char) {
        val tone = dtmfToneFor(key) ?: return
        val enabled = try {
            Settings.System.getInt(appContext.contentResolver, Settings.System.DTMF_TONE_WHEN_DIALING, 1) != 0
        } catch (_: RuntimeException) {
            true
        }
        if (!enabled) return
        synchronized(lock) {
            try {
                val generator = dtmfGenerator ?: ToneGenerator(AudioManager.STREAM_VOICE_CALL, DTMF_VOLUME)
                    .also { dtmfGenerator = it }
                generator.startTone(tone, DTMF_MS)
            } catch (error: RuntimeException) {
                CallDiagnostics.record("dtmf_tone_failed", error.javaClass.simpleName)
            }
        }
    }

    private fun stopLocked() {
        val current = track ?: return
        try {
            current.stop()
        } catch (_: IllegalStateException) {
            // Not playing.
        }
        current.release()
        CallDiagnostics.record("tone_stop", "tone=${playing?.name?.lowercase()}")
        track = null
        playing = null
    }
}

/** Plays the tones of a call. */
interface CallTonePort {
    fun play(tone: CallTone)
    fun stop()
    fun playDtmf(key: Char) = Unit
}

private const val DTMF_VOLUME = 80
private const val DTMF_MS = 150

/** The ToneGenerator tone of a keypad key, null for other characters. */
fun dtmfToneFor(key: Char): Int? = when (key) {
    '0' -> ToneGenerator.TONE_DTMF_0
    '1' -> ToneGenerator.TONE_DTMF_1
    '2' -> ToneGenerator.TONE_DTMF_2
    '3' -> ToneGenerator.TONE_DTMF_3
    '4' -> ToneGenerator.TONE_DTMF_4
    '5' -> ToneGenerator.TONE_DTMF_5
    '6' -> ToneGenerator.TONE_DTMF_6
    '7' -> ToneGenerator.TONE_DTMF_7
    '8' -> ToneGenerator.TONE_DTMF_8
    '9' -> ToneGenerator.TONE_DTMF_9
    '*' -> ToneGenerator.TONE_DTMF_S
    '#' -> ToneGenerator.TONE_DTMF_P
    'A', 'a' -> ToneGenerator.TONE_DTMF_A
    'B', 'b' -> ToneGenerator.TONE_DTMF_B
    'C', 'c' -> ToneGenerator.TONE_DTMF_C
    'D', 'd' -> ToneGenerator.TONE_DTMF_D
    else -> null
}

object NoCallTones : CallTonePort {
    override fun play(tone: CallTone) = Unit
    override fun stop() = Unit
}
