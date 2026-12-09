package org.neopbx.app

import android.app.Application
import org.neopbx.neopbx_car.CarRuntime
import org.neopbx.telecom.TelecomRuntime

/**
 * Lets a push wake start the app's Flutter engine while the app is closed: the phone rings at
 * once from native code, and Dart then fetches the caller and registers (#718).
 */
class NeoPbxApplication : Application() {
    override fun onCreate() {
        super.onCreate()
        TelecomRuntime.backgroundEngineStarter = { context ->
            MainActivity.startEngineInBackground(context)
        }
        // A car that connects while the app is closed starts the engine too (packages/car).
        CarRuntime.backgroundEngineStarter = { context ->
            MainActivity.startEngineInBackground(context)
        }
        // The call notifications of the telecom package look like the app's own (#886).
        TelecomRuntime.notificationSmallIcon = R.drawable.ic_stat_neopbx
        TelecomRuntime.notificationAccentColor = R.color.neopbx_notification_accent
    }
}
