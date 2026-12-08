package org.neopbx.telecom

import android.util.Log
import java.text.SimpleDateFormat
import java.util.ArrayDeque
import java.util.Date
import java.util.Locale
import java.util.TimeZone

/**
 * A bounded log of what happened to the phone's call audio and the call's life on Android:
 * Telecom callbacks, audio focus, mode and route changes, the foreground service, the ringer
 * and the locks. The app's diagnostics export includes it (docs/mobile.md, "Testing calls on a
 * phone").
 *
 * Entries never hold phone numbers, names, SIP logins or tokens: callers pass event names and
 * technical values only (route types, states, Android result codes).
 */
object CallDiagnostics {
    private const val TAG = "NeoPBXCall"
    private const val MAX_ENTRIES = 600

    private val lock = Any()
    private val entries = ArrayDeque<String>(MAX_ENTRIES)
    private val format = SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", Locale.ROOT).apply {
        timeZone = TimeZone.getTimeZone("UTC")
    }

    /** Overridable clock for tests. */
    @Volatile
    var clock: () -> Long = { System.currentTimeMillis() }

    fun record(event: String, detail: String = "") {
        val line = synchronized(lock) {
            val stamp = format.format(Date(clock()))
            val text = if (detail.isEmpty()) "$stamp $event" else "$stamp $event $detail"
            if (entries.size >= MAX_ENTRIES) entries.removeFirst()
            entries.addLast(text)
            text
        }
        try {
            Log.i(TAG, line)
        } catch (_: RuntimeException) {
            // android.util.Log is a stub in JVM unit tests.
        }
    }

    fun lines(): List<String> = synchronized(lock) { entries.toList() }

    fun clear() {
        synchronized(lock) { entries.clear() }
    }
}
