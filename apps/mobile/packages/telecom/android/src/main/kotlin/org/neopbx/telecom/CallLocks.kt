package org.neopbx.telecom

import android.content.Context
import android.net.wifi.WifiManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.PowerManager

/**
 * The locks a call holds while it rings or runs: a partial wake lock, so the processor keeps
 * sending the call's audio and the SIP socket's keep-alives with the screen off, and a Wi-Fi
 * lock, so Wi-Fi does not go to power save between packets and add delay.
 */
class AndroidCallLocks(context: Context) : CallLocksPort {
    private val appContext = context.applicationContext
    private val mainHandler = Handler(Looper.getMainLooper())
    private val releaseOnTimeout = Runnable { release() }
    private val lock = Any()
    private var wakeLock: PowerManager.WakeLock? = null
    private var wifiLock: WifiManager.WifiLock? = null

    override fun acquire() {
        synchronized(lock) {
            val wakeHeld = wakeLock?.isHeld == true
            val wifiHeld = wifiLock == null || wifiLock?.isHeld == true
            if (wakeHeld && wifiHeld && wifiLock != null) return
            releaseLocked(recordChange = false)
            try {
                val power = appContext.getSystemService(Context.POWER_SERVICE) as PowerManager
                wakeLock = power.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, WAKE_TAG).apply {
                    setReferenceCounted(false)
                    acquire(MAX_CALL_MS)
                }
            } catch (error: RuntimeException) {
                CallDiagnostics.record("wake_lock_failed", error.javaClass.simpleName)
            }
            try {
                val wifi = appContext.getSystemService(Context.WIFI_SERVICE) as? WifiManager
                @Suppress("DEPRECATION")
                val mode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    WifiManager.WIFI_MODE_FULL_LOW_LATENCY
                } else {
                    WifiManager.WIFI_MODE_FULL_HIGH_PERF
                }
                wifiLock = wifi?.createWifiLock(mode, WIFI_TAG)?.apply {
                    setReferenceCounted(false)
                    acquire()
                }
            } catch (error: RuntimeException) {
                CallDiagnostics.record("wifi_lock_failed", error.javaClass.simpleName)
            }
            mainHandler.removeCallbacks(releaseOnTimeout)
            mainHandler.postDelayed(releaseOnTimeout, MAX_CALL_MS)
            CallDiagnostics.record("call_locks", "held=true")
        }
    }

    override fun release() {
        synchronized(lock) {
            releaseLocked(recordChange = true)
        }
    }

    private fun releaseLocked(recordChange: Boolean) {
        mainHandler.removeCallbacks(releaseOnTimeout)
        val hadAny = wakeLock != null || wifiLock != null
        try {
            wakeLock?.takeIf { it.isHeld }?.release()
        } catch (_: RuntimeException) {
            // Released by its timeout already.
        }
        try {
            wifiLock?.takeIf { it.isHeld }?.release()
        } catch (_: RuntimeException) {
            // Released already.
        }
        wakeLock = null
        wifiLock = null
        if (recordChange && hadAny) CallDiagnostics.record("call_locks", "held=false")
    }

    companion object {
        const val WAKE_TAG = "org.neopbx.telecom:call"
        const val WIFI_TAG = "org.neopbx.telecom:call-wifi"
        private const val MAX_CALL_MS = 6 * 60 * 60 * 1000L
    }
}
