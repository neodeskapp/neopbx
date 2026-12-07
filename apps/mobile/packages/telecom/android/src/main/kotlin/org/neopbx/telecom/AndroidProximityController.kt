package org.neopbx.telecom

import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.os.Handler
import android.os.Looper
import android.os.PowerManager

/**
 * Acquires PROXIMITY_SCREEN_OFF_WAKE_LOCK during earpiece calls and observes the proximity sensor.
 */
class AndroidProximityController(context: Context) : ProximityPort, SensorEventListener {
    private val appContext = context.applicationContext
    private val powerManager = appContext.getSystemService(Context.POWER_SERVICE) as PowerManager
    private val sensorManager =
        appContext.getSystemService(Context.SENSOR_SERVICE) as? SensorManager
    private val proximitySensor: Sensor? =
        sensorManager?.getDefaultSensor(Sensor.TYPE_PROXIMITY)
    private val mainHandler = Handler(Looper.getMainLooper())
    private val lock = Any()

    private var wakeLock: PowerManager.WakeLock? = null
    private var enabled = false
    private var isNear = false
    @Volatile
    private var onProximityChanged: ((Boolean) -> Unit)? = null

    override fun setOnProximityChanged(listener: (Boolean) -> Unit) {
        onProximityChanged = listener
    }

    override fun setEnabled(enabled: Boolean) {
        var emitFar = false
        synchronized(lock) {
            if (this.enabled == enabled) {
                return
            }
            this.enabled = enabled
            if (enabled) {
                acquireWakeLockLocked()
                proximitySensor?.let { sensor ->
                    sensorManager?.registerListener(
                        this,
                        sensor,
                        SensorManager.SENSOR_DELAY_NORMAL,
                        mainHandler,
                    )
                }
            } else {
                sensorManager?.unregisterListener(this)
                releaseWakeLockLocked()
                if (isNear) {
                    isNear = false
                    emitFar = true
                }
            }
        }
        if (emitFar) {
            onProximityChanged?.invoke(false)
        }
    }

    private fun acquireWakeLockLocked() {
        if (!powerManager.isWakeLockLevelSupported(PowerManager.PROXIMITY_SCREEN_OFF_WAKE_LOCK)) {
            return
        }
        val wl = wakeLock ?: powerManager.newWakeLock(
            PowerManager.PROXIMITY_SCREEN_OFF_WAKE_LOCK,
            "org.neopbx.telecom:proximity",
        ).also {
            it.setReferenceCounted(false)
            wakeLock = it
        }
        if (!wl.isHeld) {
            try {
                wl.acquire(MAX_WAKE_LOCK_MS)
            } catch (_: SecurityException) {
                // WAKE_LOCK permission missing.
            }
        }
    }

    private fun releaseWakeLockLocked() {
        val wl = wakeLock ?: return
        if (wl.isHeld) {
            wl.release(PowerManager.RELEASE_FLAG_WAIT_FOR_NO_PROXIMITY)
        }
    }

    override fun onSensorChanged(event: SensorEvent?) {
        val sensor = proximitySensor ?: return
        val distance = event?.values?.firstOrNull() ?: return
        val nearNow = distance < sensor.maximumRange && distance < NEAR_THRESHOLD_CM
        val changed = synchronized(lock) {
            if (!enabled || nearNow == isNear) {
                false
            } else {
                isNear = nearNow
                true
            }
        }
        if (changed) {
            onProximityChanged?.invoke(nearNow)
        }
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {
        // No action required.
    }

    companion object {
        private const val MAX_WAKE_LOCK_MS = 4 * 60 * 60 * 1000L
        private const val NEAR_THRESHOLD_CM = 5.0f
    }
}
