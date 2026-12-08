package org.neopbx.telecom

import android.content.Context
import android.os.Handler
import android.os.Looper
import org.neopbx.telecom.push.PlatformPushBackend

private class AndroidMainTimeoutScheduler : CallTimeoutScheduler {
    private val handler = Handler(Looper.getMainLooper())

    override fun schedule(delayMs: Long, task: () -> Unit): AutoCloseable {
        val runnable = Runnable { task() }
        handler.postDelayed(runnable, delayMs)
        return AutoCloseable { handler.removeCallbacks(runnable) }
    }
}

/**
 * Process-level singleton holding the Android [TelecomCoordinator] and platform adapters.
 *
 * Allows [TelecomConnectionService], [CallActionReceiver] and the optional FCM service to reach
 * the coordinator before or after a FlutterEngine attaches.
 */
object TelecomRuntime {
    @Volatile
    private var initialized = false
    private lateinit var coordinator: TelecomCoordinator
    private lateinit var permissionsAdapter: AndroidPermissionsAdapter
    private lateinit var pushBackend: AndroidPushBackend

    @Volatile
    var androidAutoBrowsingHook: AndroidAutoBrowsingHook? = null

    fun getCoordinator(context: Context): TelecomCoordinator {
        ensureInitialized(context)
        return coordinator
    }

    fun getPermissionsAdapter(context: Context): AndroidPermissionsAdapter {
        ensureInitialized(context)
        return permissionsAdapter
    }

    fun getPushBackend(context: Context): AndroidPushBackend {
        ensureInitialized(context)
        return pushBackend
    }

    private fun ensureInitialized(context: Context) {
        if (initialized) return
        synchronized(this) {
            if (initialized) return
            val appContext = context.applicationContext
            AppVisibility.register(appContext)
            AppVisibility.addListener { visible ->
                if (visible) CallForegroundService.onAppVisible()
            }
            val telecomAdapter = AndroidTelecomAdapter(appContext)
            val notificationManager = CallNotificationManager(appContext)
            val audioRouter = AndroidAudioRouter(appContext)
            val proximityController = AndroidProximityController(appContext)
            val permissions = AndroidPermissionsAdapter(appContext)
            val push = PlatformPushBackend(appContext)

            permissionsAdapter = permissions
            pushBackend = push
            coordinator = TelecomCoordinator(
                telecomPort = telecomAdapter,
                notificationPort = notificationManager,
                audioRouterPort = audioRouter,
                proximityPort = proximityController,
                permissionsPort = permissions,
                pushBackend = push,
                locksPort = AndroidCallLocks(appContext),
                ringerPort = AndroidCallRinger(appContext),
                tonePort = AndroidCallTonePlayer(appContext),
                timeoutScheduler = AndroidMainTimeoutScheduler(),
            )
            initialized = true
        }
    }
}
