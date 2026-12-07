package org.neopbx.telecom

import android.content.Context
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import java.util.ArrayDeque
import java.util.UUID

/** Flutter plugin bridging Pigeon channels to [TelecomCoordinator] on Android. */
class TelecomPlugin : FlutterPlugin, ActivityAware, TelecomHostApi {
    private var appContext: Context? = null
    private var coordinator: TelecomCoordinator? = null
    private var permissionsAdapter: AndroidPermissionsAdapter? = null
    private var activityBinding: ActivityPluginBinding? = null
    private var flutterApi: TelecomFlutterApi? = null
    private var scope: CoroutineScope? = null
    private var sinkId: UUID? = null
    private val outgoingQueue = ArrayDeque<TelecomEvent>()
    private var drainJob: Job? = null
    private var detached = false

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        disableFlutterWebRtcAudioSwitch()
        val context = binding.applicationContext
        val coord = TelecomRuntime.getCoordinator(context)
        val perms = TelecomRuntime.getPermissionsAdapter(context)
        val api = TelecomFlutterApi(binding.binaryMessenger)
        val mainScope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)

        appContext = context
        coordinator = coord
        permissionsAdapter = perms
        flutterApi = api
        scope = mainScope
        detached = false

        TelecomHostApi.setUp(binding.binaryMessenger, this)
        sinkId = coord.attachEventSink { event ->
            mainScope.launch {
                enqueueEvent(api, event)
            }
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        detached = true
        drainJob?.cancel()
        drainJob = null
        val coord = coordinator
        if (coord != null && outgoingQueue.isNotEmpty()) {
            coord.rebufferEventsAtFront(outgoingQueue.toList())
            outgoingQueue.clear()
        }
        coord?.detachEventSink(sinkId)
        sinkId = null
        TelecomHostApi.setUp(binding.binaryMessenger, null)
        scope?.cancel()
        scope = null
        flutterApi = null
        coordinator = null
        permissionsAdapter = null
        appContext = null
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activityBinding = binding
        permissionsAdapter?.let { adapter ->
            adapter.attachActivity(binding.activity)
            binding.addRequestPermissionsResultListener(adapter)
        }
    }

    override fun onDetachedFromActivityForConfigChanges() {
        detachActivity()
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        onAttachedToActivity(binding)
    }

    override fun onDetachedFromActivity() {
        detachActivity()
    }

    private fun detachActivity() {
        permissionsAdapter?.let { adapter ->
            activityBinding?.removeRequestPermissionsResultListener(adapter)
            adapter.attachActivity(null)
        }
        activityBinding = null
    }

    private fun disableFlutterWebRtcAudioSwitch() {
        runCatching {
            val cls = Class.forName("com.cloudwebrtc.webrtc.audio.AudioSwitchManager")
            val method = cls.getMethod("setAudioSessionManagementEnabled", Boolean::class.javaPrimitiveType)
            method.invoke(null, false)
        }
    }

    private fun requireCoordinator(): TelecomCoordinator {
        return coordinator
            ?: throw FlutterError("not_attached", "Telecom plugin is not attached to an engine", null)
    }

    private inline fun <T> guard(block: () -> T): T {
        return try {
            block()
        } catch (error: TelecomError) {
            throw error.toFlutterError()
        }
    }

    override suspend fun configure(config: WireTelecomConfig) = guard {
        requireCoordinator().configure(config)
    }

    override suspend fun reportIncomingCall(request: WireIncomingCallRequest) = guard {
        requireCoordinator().reportIncomingCall(request)
    }

    override suspend fun startOutgoingCall(request: WireOutgoingCallRequest) = guard {
        requireCoordinator().startOutgoingCall(request)
    }

    override suspend fun updateCall(update: WireCallUpdate) = guard {
        requireCoordinator().updateCall(update)
    }

    override suspend fun reportOutgoingCallConnecting(callId: String) = guard {
        requireCoordinator().reportOutgoingCallConnecting(callId)
    }

    override suspend fun reportCallConnected(callId: String) = guard {
        requireCoordinator().reportCallConnected(callId)
    }

    override suspend fun setHeld(callId: String, held: Boolean) = guard {
        requireCoordinator().setHeld(callId, held)
    }

    override suspend fun setMuted(callId: String, muted: Boolean) = guard {
        requireCoordinator().setMuted(callId, muted)
    }

    override suspend fun swapCalls(activeCallId: String, heldCallId: String) = guard {
        requireCoordinator().swapCalls(activeCallId, heldCallId)
    }

    override suspend fun groupCalls(callId: String, groupWithCallId: String) = guard {
        requireCoordinator().groupCalls(callId, groupWithCallId)
    }

    override suspend fun endCall(callId: String, reason: WireEndReason) = guard {
        requireCoordinator().endCall(callId, reason)
    }

    override suspend fun getAudioRoutes(): List<WireAudioRoute> = guard {
        requireCoordinator().getAudioRoutes()
    }

    override suspend fun getCurrentAudioRoute(): WireAudioRoute? = guard {
        requireCoordinator().getCurrentAudioRoute()
    }

    override suspend fun setAudioRoute(routeId: String) = guard {
        requireCoordinator().setAudioRoute(routeId)
    }

    override suspend fun setProximityEnabled(enabled: Boolean) = guard {
        requireCoordinator().setProximityEnabled(enabled)
    }

    override suspend fun registerForPush(): WirePushTokens = guard {
        requireCoordinator().registerForPush()
    }

    override suspend fun simulatePush(payload: WirePushWakePayload) = guard {
        requireCoordinator().simulatePush(payload)
    }

    override suspend fun getPermissionsStatus(): WirePermissionsStatus = guard {
        requireCoordinator().getPermissionsStatus()
    }

    override suspend fun requestPermissions(): WirePermissionsStatus {
        return try {
            requireCoordinator().requestPermissions()
        } catch (error: TelecomError) {
            throw error.toFlutterError()
        }
    }

    override suspend fun openBatteryOptimizationSettings() = guard {
        requireCoordinator().openBatteryOptimizationSettings()
    }

    override suspend fun openFullScreenIntentSettings() = guard {
        requireCoordinator().openFullScreenIntentSettings()
    }

    private fun enqueueEvent(api: TelecomFlutterApi, event: TelecomEvent) {
        if (detached) {
            coordinator?.rebufferEventsAtFront(listOf(event))
            return
        }
        outgoingQueue.addLast(event)
        if (drainJob?.isActive == true) {
            return
        }
        val activeScope = scope ?: return
        drainJob = activeScope.launch {
            var channelNotReadyAttempts = 0
            while (!detached && outgoingQueue.isNotEmpty()) {
                val next = outgoingQueue.peekFirst() ?: break
                try {
                    sendEvent(api, next)
                    if (outgoingQueue.isNotEmpty()) {
                        outgoingQueue.removeFirst()
                    }
                    channelNotReadyAttempts = 0
                } catch (error: FlutterError) {
                    if (error.code == "channel-error" && channelNotReadyAttempts < 100) {
                        channelNotReadyAttempts++
                        delay(50L)
                        continue
                    }
                    if (outgoingQueue.isNotEmpty()) {
                        outgoingQueue.removeFirst()
                    }
                    channelNotReadyAttempts = 0
                } catch (_: Throwable) {
                    if (outgoingQueue.isNotEmpty()) {
                        outgoingQueue.removeFirst()
                    }
                    channelNotReadyAttempts = 0
                }
            }
        }
    }

    private suspend fun sendEvent(api: TelecomFlutterApi, event: TelecomEvent) {
        when (event) {
            is TelecomEvent.CallAnswered -> api.onCallAnswered(event.callId)
            is TelecomEvent.CallEnded -> api.onCallEnded(event.callId, event.reason)
            is TelecomEvent.CallHeld -> api.onCallHeld(event.callId, event.held)
            is TelecomEvent.CallMuted -> api.onCallMuted(event.callId, event.muted)
            is TelecomEvent.CallDtmf -> api.onCallDtmf(event.callId, event.digits)
            is TelecomEvent.CallsGrouped ->
                api.onCallsGrouped(event.callId, event.groupWithCallId)
            is TelecomEvent.CallsSwapped ->
                api.onCallsSwapped(event.activeCallId, event.heldCallId)
            is TelecomEvent.OutgoingCallStarted ->
                api.onOutgoingCallStarted(event.callId, event.handle, event.hasVideo)
            is TelecomEvent.AudioSessionStateChanged ->
                api.onAudioSessionStateChanged(event.active)
            is TelecomEvent.AudioRoutesChanged ->
                api.onAudioRoutesChanged(event.routes, event.current)
            is TelecomEvent.ProximityChanged -> api.onProximityChanged(event.isNear)
            is TelecomEvent.PushTokensChanged -> api.onPushTokensChanged(event.tokens)
            is TelecomEvent.PushWakeReceived ->
                api.onPushWakeReceived(event.payload, event.provisionalCallId)
        }
    }
}
