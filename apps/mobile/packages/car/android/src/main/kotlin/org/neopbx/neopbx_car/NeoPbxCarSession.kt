package org.neopbx.neopbx_car

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import androidx.car.app.Screen
import androidx.car.app.Session
import androidx.car.app.constraints.ConstraintManager
import androidx.core.content.ContextCompat
import androidx.lifecycle.DefaultLifecycleObserver
import androidx.lifecycle.LifecycleOwner

/**
 * Android Auto session lifecycle manager for NeoPBX.
 *
 * Reports connection state, phone lock state, and the head unit's list item
 * limit back to Dart through [CarDataStore], and routes voice call intents
 * sent into the car session to the same call-request stream.
 */
class NeoPbxCarSession(
    private val store: CarDataStore = CarDataStore.shared,
) : Session() {

    private var lockReceiverRegistered = false
    private val lockReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            reportConnectedState(connected = true)
        }
    }

    init {
        lifecycle.addObserver(
            object : DefaultLifecycleObserver {
                override fun onStart(owner: LifecycleOwner) {
                    registerLockReceiverIfNeeded()
                    reportConnectedState(connected = true)
                }

                override fun onStop(owner: LifecycleOwner) {
                    unregisterLockReceiverIfNeeded()
                }

                override fun onDestroy(owner: LifecycleOwner) {
                    unregisterLockReceiverIfNeeded()
                    reportConnectedState(connected = false)
                }
            },
        )
    }

    override fun onCreateScreen(intent: Intent): Screen {
        registerLockReceiverIfNeeded()
        reportConnectedState(connected = true)
        handleIncomingIntent(intent)
        return CarHomeScreen(carContext, store)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        handleIncomingIntent(intent)
    }

    private fun handleIncomingIntent(intent: Intent) {
        if (!CarFormatting.isUserUnlocked(carContext) || !store.isCallAllowedBySnapshot()) {
            return
        }
        val known = store.currentDonatedContacts().ifEmpty {
            store.currentSnapshot().favourites
        }
        val request = CarVoiceIntentParser.parse(intent, known) ?: return
        store.enqueueOrDispatchCall(request)
    }

    private fun registerLockReceiverIfNeeded() {
        if (lockReceiverRegistered) {
            return
        }
        runCatching {
            val filter = IntentFilter().apply {
                addAction(Intent.ACTION_USER_PRESENT)
                addAction(Intent.ACTION_SCREEN_OFF)
            }
            ContextCompat.registerReceiver(
                carContext,
                lockReceiver,
                filter,
                ContextCompat.RECEIVER_NOT_EXPORTED,
            )
            lockReceiverRegistered = true
        }
    }

    private fun unregisterLockReceiverIfNeeded() {
        if (!lockReceiverRegistered) {
            return
        }
        runCatching {
            carContext.unregisterReceiver(lockReceiver)
        }
        lockReceiverRegistered = false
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

        val phoneLocked = runCatching {
            CarFormatting.isPhoneLocked(carContext)
        }.getOrDefault(false)

        store.updateDrivingState(
            WireDrivingState(
                connected = connected,
                platform = if (connected) WireCarPlatform.ANDROID_AUTO else WireCarPlatform.NONE,
                driving = false,
                phoneLocked = phoneLocked,
                maxListItems = CarFormatting.clampListLimit(hostLimit).toLong(),
            ),
        )
    }
}
