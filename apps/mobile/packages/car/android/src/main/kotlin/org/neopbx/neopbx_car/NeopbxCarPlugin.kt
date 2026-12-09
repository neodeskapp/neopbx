package org.neopbx.neopbx_car

import android.content.Context
import android.content.Intent
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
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

    companion object {
        const val EXTRA_INTENT_CONSUMED = "org.neopbx.car.EXTRA_INTENT_CONSUMED"
    }

    private var applicationContext: Context? = null
    private var flutterApi: CarFlutterApi? = null
    private var activityBinding: ActivityPluginBinding? = null
    private var scope: CoroutineScope? = null
    private var engineDispatcher: CarActionDispatcher? = null
    private var testHostChannel: MethodChannel? = null

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        applicationContext = flutterPluginBinding.applicationContext
        val api = CarFlutterApi(flutterPluginBinding.binaryMessenger)
        flutterApi = api
        val mainScope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)
        scope = mainScope

        CarHostApi.setUp(flutterPluginBinding.binaryMessenger, this)
        val dispatcher = object : CarActionDispatcher {
            override fun dispatchCallRequest(request: WireCallRequest) {
                mainScope.launch {
                    runCatching { api.onCallRequested(request) }
                }
            }

            override fun dispatchAction(request: WireCarActionRequest) {
                mainScope.launch {
                    runCatching { api.onAction(request) }
                }
            }

            override fun dispatchDrivingState(state: WireDrivingState) {
                mainScope.launch {
                    runCatching { api.onDrivingStateChanged(state) }
                }
            }
        }
        engineDispatcher = dispatcher
        store.setDispatcher(dispatcher)
        val debuggable = (flutterPluginBinding.applicationContext.applicationInfo.flags and
            android.content.pm.ApplicationInfo.FLAG_DEBUGGABLE) != 0
        if (debuggable) {
            testHostChannel = attachTestHost(flutterPluginBinding.binaryMessenger)
        }
    }

    /**
     * The car the end-to-end test drives (CarTestHost.kt). It lives in the debug source set, so a
     * release build has no class to find and no channel is made.
     */
    private fun attachTestHost(messenger: BinaryMessenger): MethodChannel? = runCatching {
        Class.forName("org.neopbx.neopbx_car.CarTestHostRegistrar")
            .getMethod("attach", CarDataStore::class.java, BinaryMessenger::class.java)
            .invoke(null, store, messenger) as MethodChannel
    }.getOrNull()

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        engineDispatcher?.let { store.clearDispatcher(it) }
        engineDispatcher = null
        CarHostApi.setUp(binding.binaryMessenger, null)
        testHostChannel?.setMethodCallHandler(null)
        testHostChannel = null
        scope?.cancel()
        scope = null
        flutterApi = null
        applicationContext = null
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activityBinding = binding
        binding.addOnNewIntentListener(this)
        handleActivityIntent(binding.activity.intent, binding.activity)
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
        val context = activityBinding?.activity ?: applicationContext
        return handleActivityIntent(intent, context)
    }

    internal fun handleActivityIntent(intent: Intent?, context: Context? = applicationContext): Boolean {
        if (intent == null) {
            return false
        }
        if ((intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY) != 0) {
            return false
        }
        if (intent.getBooleanExtra(EXTRA_INTENT_CONSUMED, false)) {
            return false
        }
        if (context != null && CarFormatting.isPhoneLocked(context)) {
            return false
        }
        if (!store.isCallAllowed()) {
            return false
        }
        val request = CarVoiceIntentParser.parse(
            intent = intent,
            knownContacts = store.currentVoiceContacts(),
            allowRawTelIntent = false,
        ) ?: return false
        intent.putExtra(EXTRA_INTENT_CONSUMED, true)
        // Any installed app can send neopbx://call. Only the app's own shortcuts (started by the
        // launcher or the Assistant) carry the install's token; anything else opens the app on
        // the number and places nothing (#980).
        val trusted = context != null && CarContactShortcuts.isOwnShortcut(context, intent)
        store.enqueueOrDispatchCall(request.copy(trusted = trusted))
        return true
    }

    override fun updateModel(model: WireCarModel) {
        store.updateModel(model)
    }

    override fun donateContacts(contacts: List<WireVoiceContact>) {
        store.updateVoiceContacts(contacts)
        val context = applicationContext ?: return
        CarContactShortcuts.syncShortcuts(context, contacts)
    }

    override fun getCapabilities(): WireCarCapabilities {
        val maxItems = CarFormatting.clampListLimit(store.currentDrivingState().maxListItems.toInt())
        return WireCarCapabilities(
            platform = WireCarPlatform.ANDROID_AUTO,
            carUiEnabled = true,
            voiceCallingSupported = true,
            maxListItems = maxItems.toLong(),
            maxTabs = 4L,
        )
    }

    override fun getDrivingState(): WireDrivingState {
        val current = store.currentDrivingState()
        val ctx = applicationContext ?: return current
        val locked = CarFormatting.isPhoneLocked(ctx)
        return if (current.phoneLocked == locked) {
            current
        } else {
            current.copy(phoneLocked = locked)
        }
    }

    override fun takePendingCallRequests(): List<WireCallRequest> {
        return store.takePendingCallRequests()
    }

    override fun takePendingActions(): List<WireCarActionRequest> {
        return store.takePendingActions()
    }
}
