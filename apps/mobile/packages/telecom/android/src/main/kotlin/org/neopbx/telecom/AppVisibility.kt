package org.neopbx.telecom

import android.app.Activity
import android.app.Application
import android.content.Context
import android.os.Bundle

/**
 * Whether one of the app's activities is on screen.
 *
 * Android grants the microphone to a foreground service only when the service enters the
 * foreground (with the microphone type) while the app is visible or from a notification the
 * person tapped. The call's foreground service therefore adds the microphone type whenever the
 * app becomes visible during a call (docs/mobile.md, "Calls in the background").
 */
object AppVisibility {
    private val lock = Any()
    private var started = 0
    private var registered = false
    private val listeners = ArrayList<(Boolean) -> Unit>()

    fun register(context: Context) {
        val app = context.applicationContext as? Application ?: return
        synchronized(lock) {
            if (registered) return
            registered = true
        }
        app.registerActivityLifecycleCallbacks(
            object : Application.ActivityLifecycleCallbacks {
                override fun onActivityStarted(activity: Activity) = changeStarted(+1)

                override fun onActivityStopped(activity: Activity) = changeStarted(-1)

                override fun onActivityCreated(activity: Activity, savedInstanceState: Bundle?) = Unit

                override fun onActivityResumed(activity: Activity) = Unit

                override fun onActivityPaused(activity: Activity) = Unit

                override fun onActivitySaveInstanceState(activity: Activity, outState: Bundle) = Unit

                override fun onActivityDestroyed(activity: Activity) = Unit
            },
        )
    }

    val isVisible: Boolean
        get() = synchronized(lock) { started > 0 }

    fun addListener(listener: (Boolean) -> Unit) {
        synchronized(lock) { listeners.add(listener) }
    }

    internal fun changeStarted(delta: Int) {
        val (before, after, current) = synchronized(lock) {
            val was = started > 0
            started = (started + delta).coerceAtLeast(0)
            Triple(was, started > 0, listeners.toList())
        }
        if (before != after) {
            CallDiagnostics.record("app_visible", "visible=$after")
            for (listener in current) listener(after)
        }
    }
}
