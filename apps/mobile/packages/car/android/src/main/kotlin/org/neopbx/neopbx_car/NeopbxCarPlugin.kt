package org.neopbx.neopbx_car

import android.content.Context
import android.content.Intent
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.PluginRegistry
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch

/**
 * Flutter plugin entry point bridging Dart [CarHostApi] / [CarFlutterApi]
 * calls with [CarDataStore], Android Auto [NeoPbxCarAppService] and Google
 * Assistant voice intents.
 */
class NeopbxCarPlugin(
    private val store: CarDataStore = CarDataStore.shared,
) : FlutterPlugin,
    ActivityAware,
    PluginRegistry.NewIntentListener,
    CarHostApi {

    private var applicationContext: Context? = null
    private var flutterApi: CarFlutterApi? = null
    private var activityBinding: ActivityPluginBinding? = null
    private var scope: CoroutineScope? = null

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        applicationContext = flutterPluginBinding.applicationContext
        val api = CarFlutterApi(flutterPluginBinding.binaryMessenger)
        flutterApi = api
        val mainScope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)
        scope = mainScope

        CarHostApi.setUp(flutterPluginBinding.binaryMessenger, this)
        store.setDispatcher(
            object : CarActionDispatcher {
                override fun dispatchCallRequest(request: WireCallRequest) {
                    mainScope.launch {
                        runCatching { api.onCallRequested(request) }
                    }
                }

                override fun dispatchVoicemailRequest(request: WireVoicemailRequest) {
                    mainScope.launch {
                        runCatching { api.onVoicemailRequested(request) }
                    }
                }

                override fun dispatchDrivingState(state: WireDrivingState) {
                    mainScope.launch {
                        runCatching { api.onDrivingStateChanged(state) }
                    }
                }
            },
        )
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        store.setDispatcher(null)
        CarHostApi.setUp(binding.binaryMessenger, null)
        scope?.cancel()
        scope = null
        flutterApi = null
        applicationContext = null
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activityBinding = binding
        binding.addOnNewIntentListener(this)
        handleActivityIntent(binding.activity.intent)
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activityBinding?.removeOnNewIntentListener(this)
        activityBinding = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activityBinding = binding
        binding.addOnNewIntentListener(this)
    }

    override fun onDetachedFromActivity() {
        activityBinding?.removeOnNewIntentListener(this)
        activityBinding = null
    }

    override fun onNewIntent(intent: Intent): Boolean {
        return handleActivityIntent(intent)
    }

    private fun handleActivityIntent(intent: Intent?): Boolean {
        val known = store.currentDonatedContacts().ifEmpty {
            store.currentSnapshot().favourites
        }
        val request = CarVoiceIntentParser.parse(intent, known) ?: return false
        store.enqueueOrDispatchCall(request)
        return true
    }

    override fun updateSnapshot(snapshot: WireCarSnapshot) {
        store.updateSnapshot(snapshot)
    }

    override fun updateStrings(strings: WireCarStrings) {
        store.updateStrings(strings)
    }

    override fun donateContacts(contacts: List<WireFavourite>) {
        store.updateDonatedContacts(contacts)
        val context = applicationContext ?: return
        CarContactShortcuts.syncShortcuts(context, contacts)
    }

    override fun getCapabilities(): WireCarCapabilities {
        val maxItems = CarFormatting.clampListLimit(
            store.currentDrivingState().maxListItems.toInt(),
        )
        return WireCarCapabilities(
            platform = WireCarPlatform.ANDROID_AUTO,
            carUiEnabled = true,
            keypadAllowed = false,
            voiceCallingSupported = true,
            maxListItems = maxItems.toLong(),
            maxTabs = 3L,
        )
    }

    override fun getDrivingState(): WireDrivingState {
        return store.currentDrivingState()
    }

    override fun takePendingCallRequests(): List<WireCallRequest> {
        return store.takePendingCallRequests()
    }

    override fun takePendingVoicemailRequests(): List<WireVoicemailRequest> {
        return store.takePendingVoicemailRequests()
    }
}
