package org.neopbx.neopbx_car

import android.content.Intent
import androidx.car.app.Screen
import androidx.car.app.Session
import androidx.car.app.constraints.ConstraintManager
import androidx.lifecycle.DefaultLifecycleObserver
import androidx.lifecycle.LifecycleOwner

/**
 * Android Auto session lifecycle manager for NeoPBX.
 *
 * Reports connection state and the head unit's list item limit back to Dart
 * through [CarDataStore], and routes voice call intents sent into the car
 * session to the same call-request stream.
 */
class NeoPbxCarSession(
    private val store: CarDataStore = CarDataStore.shared,
) : Session() {

    init {
        lifecycle.addObserver(
            object : DefaultLifecycleObserver {
                override fun onStart(owner: LifecycleOwner) {
                    reportConnectedState(connected = true)
                }

                override fun onDestroy(owner: LifecycleOwner) {
                    reportConnectedState(connected = false)
                }
            },
        )
    }

    override fun onCreateScreen(intent: Intent): Screen {
        reportConnectedState(connected = true)
        handleIncomingIntent(intent)
        return CarHomeScreen(carContext, store)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        handleIncomingIntent(intent)
    }

    private fun handleIncomingIntent(intent: Intent) {
        val known = store.currentDonatedContacts().ifEmpty {
            store.currentSnapshot().favourites
        }
        val request = CarVoiceIntentParser.parse(intent, known) ?: return
        store.enqueueOrDispatchCall(request)
    }

    private fun reportConnectedState(connected: Boolean) {
        val hostLimit = if (connected && carContext.carAppApiLevel >= 2) {
            runCatching {
                val manager = carContext.getCarService(ConstraintManager::class.java)
                manager.getContentLimit(ConstraintManager.CONTENT_LIMIT_TYPE_LIST)
            }.getOrDefault(CarDataStore.DEFAULT_MAX_LIST_ITEMS)
        } else {
            CarDataStore.DEFAULT_MAX_LIST_ITEMS
        }

        store.updateDrivingState(
            WireDrivingState(
                connected = connected,
                platform = if (connected) WireCarPlatform.ANDROID_AUTO else WireCarPlatform.NONE,
                driving = false,
                maxListItems = CarFormatting.clampListLimit(hostLimit).toLong(),
            ),
        )
    }
}
