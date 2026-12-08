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

internal interface ToneAudioTrack {
    fun writeNonBlocking(samples: ShortArray, offset: Int, count: Int): Int
    fun start()
    fun abort()
    fun release()
}

private class PlatformToneAudioTrack(private val track: AudioTrack) : ToneAudioTrack {
    override fun writeNonBlocking(samples: ShortArray, offset: Int, count: Int): Int {
        return try {
            track.write(samples, offset, count, AudioTrack.WRITE_NON_BLOCKING)
        } catch (_: RuntimeException) {
            AudioTrack.ERROR_INVALID_OPERATION
        }
    }

    override fun start() {
        track.play()
    }

    override fun abort() {
        try {
            track.pause()
            track.flush()
            track.stop()
        } catch (_: IllegalStateException) {
            // Not playing.
        }
    }

    override fun release() {
        abort()
        try {
            track.release()
        } catch (_: RuntimeException) {
            // Already released.
        }
    }
}

private fun buildPlatformToneTrack(): ToneAudioTrack {
    val minBytes = AudioTrack.getMinBufferSize(
        CallTone.SAMPLE_RATE,
        AudioFormat.CHANNEL_OUT_MONO,
        AudioFormat.ENCODING_PCM_16BIT,
    )
    val safeMin = if (minBytes > 0) minBytes else STREAM_BUFFER_SAMPLES * 2
    val bufferBytes = maxOf(safeMin, STREAM_BUFFER_SAMPLES * 2)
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
        .setTransferMode(AudioTrack.MODE_STREAM)
        .setBufferSizeInBytes(bufferBytes)
        .build()
    return PlatformToneAudioTrack(audioTrack)
}

/**
 * Plays [CallTone]s on the call's own stream (voice communication), so they come out where the
 * call's audio comes out (earpiece, speaker or headset) at the call's volume. A tone on the media
 * stream during a call goes elsewhere or is held back by the phone.
 *
 * Audio is pushed in 20 ms streaming chunks so loop playback keeps going across Telecom audio mode
 * and route switches, and stops with an immediate buffer flush when the call is answered or ends.
 */
class AndroidCallTonePlayer internal constructor(
    context: Context?,
    private val trackFactory: () -> ToneAudioTrack,
    private val pollMs: Long = POLL_MS,
    private val stallReopenMs: Long = STALL_REOPEN_MS,
    private val oneShotDrainMs: Long = ONE_SHOT_DRAIN_MS,
) : CallTonePort {
    constructor(context: Context) : this(
        context = context.applicationContext,
        trackFactory = ::buildPlatformToneTrack,
    )

    private val appContext = context?.applicationContext
    private val lock = Any()
    private var dtmfGenerator: ToneGenerator? = null
    private var session: ToneSession? = null

    override fun play(tone: CallTone) {
        synchronized(lock) {
            val current = session
            if (current != null && current.tone == tone && tone.loops && current.isAlive()) {
                return
            }
            stopLocked()
            val samples = CallTone.pcm(tone)
            try {
                val initialTrack = trackFactory()
                val startOffset = try {
                    prefillAndStart(initialTrack, samples, 0)
                } catch (error: RuntimeException) {
                    initialTrack.release()
                    throw error
                }
                val next = ToneSession(tone, samples, initialTrack, startOffset)
                session = next
                next.start()
                CallDiagnostics.record("tone_play", "tone=${tone.name.lowercase()}")
            } catch (error: RuntimeException) {
                CallDiagnostics.record("tone_failed", "tone=${tone.name.lowercase()} ${error.javaClass.simpleName}")
            }
        }
    }

    override fun stop() {
        synchronized(lock) { stopLocked() }
    }

    override fun onRouteChanged() {
        synchronized(lock) { session }?.requestReopen()
    }

    /**
     * The tone of a key pressed on the in-call keypad, in the call's audio, when the phone's
     * "Dial pad tones" setting is on (as the phone's own dialer does).
     */
    override fun playDtmf(key: Char) {
        val tone = dtmfToneFor(key) ?: return
        val resolver = appContext?.contentResolver
        val enabled = if (resolver == null) {
            true
        } else {
            try {
                Settings.System.getInt(resolver, Settings.System.DTMF_TONE_WHEN_DIALING, 1) != 0
            } catch (_: RuntimeException) {
                true
            }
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
        val current = session ?: return
        session = null
        current.stop()
        CallDiagnostics.record("tone_stop", "tone=${current.tone.name.lowercase()}")
    }

    private fun onSessionFinished(finished: ToneSession) {
        synchronized(lock) {
            if (session === finished) {
                session = null
            }
        }
    }

    private fun prefillAndStart(track: ToneAudioTrack, samples: ShortArray, startOffset: Int): Int {
        var offset = startOffset
        var remainingPrefill = minOf(STREAM_BUFFER_SAMPLES, samples.size - offset)
        while (remainingPrefill > 0) {
            val written = track.writeNonBlocking(samples, offset, minOf(CHUNK_SAMPLES, remainingPrefill))
            if (written <= 0) break
            offset += written
            remainingPrefill -= written
        }
        track.start()
        return offset
    }

    private inner class ToneSession(
        val tone: CallTone,
        private val samples: ShortArray,
        initialTrack: ToneAudioTrack,
        private val initialOffset: Int,
    ) {
        private val trackLock = Any()
        private var currentTrack: ToneAudioTrack? = initialTrack

        @Volatile
        var active: Boolean = true
            private set

        @Volatile
        private var reopenRequested: Boolean = false

        private val thread = Thread(::runLoop, "neopbx-call-tone").apply {
            isDaemon = true
        }

        fun start() {
            thread.start()
        }

        fun isAlive(): Boolean = active && thread.isAlive

        fun requestReopen() {
            if (tone.loops && active) {
                reopenRequested = true
            }
        }

        fun stop() {
            active = false
            synchronized(trackLock) {
                currentTrack?.abort()
            }
            thread.interrupt()
        }

        private fun runLoop() {
            var offset = if (initialOffset >= samples.size) {
                if (tone.loops) 0 else samples.size
            } else {
                initialOffset
            }
            var lastAdvanceMs = monotonicMs()
            try {
                if (!tone.loops && offset >= samples.size) {
                    drainOneShot()
                    return
                }
                while (active) {
                    if (reopenRequested) {
                        reopenRequested = false
                        val reopenedOffset = reopenTrack()
                        if (reopenedOffset >= 0) {
                            offset = if (reopenedOffset >= samples.size && tone.loops) 0 else reopenedOffset
                            lastAdvanceMs = monotonicMs()
                            CallDiagnostics.record("tone_reopen", "tone=${tone.name.lowercase()} reason=route")
                        }
                    }
                    val count = minOf(CHUNK_SAMPLES, samples.size - offset)
                    val written = synchronized(trackLock) {
                        if (!active) return@synchronized 0
                        val t = currentTrack ?: return@synchronized AudioTrack.ERROR_INVALID_OPERATION
                        t.writeNonBlocking(samples, offset, count)
                    }
                    if (!active) break
                    val now = monotonicMs()
                    if (written < 0) {
                        val reopenedOffset = reopenTrack()
                        if (reopenedOffset < 0) break
                        offset = if (reopenedOffset >= samples.size && tone.loops) 0 else reopenedOffset
                        lastAdvanceMs = monotonicMs()
                        CallDiagnostics.record("tone_reopen", "tone=${tone.name.lowercase()} reason=error")
                        continue
                    }
                    if (written > 0) {
                        offset += written
                        lastAdvanceMs = now
                        if (offset >= samples.size) {
                            if (tone.loops) {
                                offset = 0
                            } else {
                                drainOneShot()
                                break
                            }
                        }
                    } else if (now - lastAdvanceMs >= stallReopenMs) {
                        val reopenedOffset = reopenTrack()
                        if (reopenedOffset < 0) break
                        offset = if (reopenedOffset >= samples.size && tone.loops) 0 else reopenedOffset
                        lastAdvanceMs = monotonicMs()
                        CallDiagnostics.record("tone_reopen", "tone=${tone.name.lowercase()} reason=stall")
                        continue
                    }
                    if (written < count) {
                        try {
                            Thread.sleep(pollMs)
                        } catch (_: InterruptedException) {
                            if (!active) break
                        }
                    }
                }
            } finally {
                val toRelease = synchronized(trackLock) {
                    val t = currentTrack
                    currentTrack = null
                    t
                }
                toRelease?.release()
                onSessionFinished(this)
            }
        }

        private fun reopenTrack(): Int {
            if (!active) return -1
            val replacement = try {
                trackFactory()
            } catch (_: RuntimeException) {
                return -1
            }
            val nextOffset = try {
                prefillAndStart(replacement, samples, 0)
            } catch (_: RuntimeException) {
                replacement.release()
                return -1
            }
            var old: ToneAudioTrack? = null
            var kept = false
            synchronized(trackLock) {
                if (active) {
                    old = currentTrack
                    currentTrack = replacement
                    kept = true
                }
            }
            return if (kept) {
                old?.release()
                nextOffset
            } else {
                replacement.release()
                -1
            }
        }

        private fun drainOneShot() {
            if (oneShotDrainMs <= 0L) return
            val deadline = monotonicMs() + oneShotDrainMs
            while (active) {
                val remaining = deadline - monotonicMs()
                if (remaining <= 0L) break
                try {
                    Thread.sleep(minOf(pollMs, remaining))
                } catch (_: InterruptedException) {
                    break
                }
            }
        }
    }
}

/** Plays the tones of a call. */
interface CallTonePort {
    fun play(tone: CallTone)
    fun stop()
    fun playDtmf(key: Char) = Unit
    fun onRouteChanged() = Unit
}

private const val CHUNK_SAMPLES = CallTone.SAMPLE_RATE / 50 // 20 ms
private const val STREAM_BUFFER_SAMPLES = CHUNK_SAMPLES * 6 // 120 ms
private const val POLL_MS = 10L
private const val STALL_REOPEN_MS = 500L
private const val ONE_SHOT_DRAIN_MS = 200L
private const val DTMF_VOLUME = 80
private const val DTMF_MS = 150

private fun monotonicMs(): Long = System.nanoTime() / 1_000_000L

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
