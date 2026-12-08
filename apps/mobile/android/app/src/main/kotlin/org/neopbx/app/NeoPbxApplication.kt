package org.neopbx.app

import android.app.Application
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
    }
}
