package org.neopbx.neopbx_car

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import androidx.car.app.Screen
import androidx.car.app.Session
import androidx.core.content.ContextCompat
import androidx.lifecycle.DefaultLifecycleObserver
import androidx.lifecycle.LifecycleOwner

/**
 * One connection to Android Auto. It starts the app's engine when the app was closed, tells
 * Dart that a car is connected (with the car's list limit and the phone's lock), and passes call
 * intents sent into the car session (Assistant, the car's call button) on as call requests.
 *
 * Android Auto applies its driving restrictions itself and gives an app no motion signal without
 * the car's speed permission, so [WireDrivingState.driving] stays false here; the bridge in Dart
 * limits refreshes instead (#740).
 */
class NeoPbxCarSession(
    private val store: CarDataStore = CarDataStore.shared,
) : Session() {

    private var receiverRegistered = false
    private val lockReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) = report(connected = true)
    }

    init {
        lifecycle.addObserver(
            object : DefaultLifecycleObserver {
                override fun onStart(owner: LifecycleOwner) {
                    registerReceiver()
                    report(connected = true)
                }

                override fun onStop(owner: LifecycleOwner) = unregisterReceiver()

                override fun onDestroy(owner: LifecycleOwner) {
                    unregisterReceiver()
                    report(connected = false)
                }
            },
        )
    }

    override fun onCreateScreen(intent: Intent): Screen {
        if (!store.hasModelFromDart()) {
            runCatching { CarRuntime.backgroundEngineStarter?.invoke(carContext.applicationContext) }
        }
        registerReceiver()
        report(connected = true)
        handleIntent(intent)
        return CarRootScreen(carContext, store)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        handleIntent(intent)
    }

    private fun handleIntent(intent: Intent) {
        if (!CarFormatting.isUserUnlocked(carContext) || !store.isCallAllowed()) return
        val request = CarVoiceIntentParser.parse(intent, store.currentVoiceContacts()) ?: return
        // Only an allowed car host binds the session (NeoPbxCarAppService), so the platform
        // vouches for its call intents: the car's call button, the Assistant in the car.
        store.enqueueOrDispatchCall(request.copy(trusted = true))
    }

    private fun registerReceiver() {
        if (receiverRegistered) return
        runCatching {
            val filter = IntentFilter().apply {
                addAction(Intent.ACTION_USER_PRESENT)
                addAction(Intent.ACTION_SCREEN_OFF)
                addAction(Intent.ACTION_USER_UNLOCKED)
            }
            ContextCompat.registerReceiver(carContext, lockReceiver, filter, ContextCompat.RECEIVER_NOT_EXPORTED)
            receiverRegistered = true
        }
    }

    private fun unregisterReceiver() {
        if (!receiverRegistered) return
        runCatching { carContext.unregisterReceiver(lockReceiver) }
        receiverRegistered = false
    }

    private fun report(connected: Boolean) {
        val limit = if (connected) carContext.hostListLimit() else CarDataStore.DEFAULT_MAX_LIST_ITEMS
        val locked = runCatching { CarFormatting.isPhoneLocked(carContext) }.getOrDefault(false)
        store.updateDrivingState(
            WireDrivingState(
                connected = connected,
                platform = if (connected) WireCarPlatform.ANDROID_AUTO else WireCarPlatform.NONE,
                driving = false,
                phoneLocked = locked,
                maxListItems = limit.toLong(),
            ),
        )
    }
}
