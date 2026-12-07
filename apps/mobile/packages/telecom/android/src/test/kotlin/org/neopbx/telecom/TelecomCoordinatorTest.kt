package org.neopbx.telecom

import android.media.AudioDeviceInfo
import android.telecom.DisconnectCause
import kotlinx.coroutines.test.runTest
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

private class FakeTelecomPort : TelecomPlatformPort {
    var registeredConfig: WireTelecomConfig? = null
    var phoneAccountEnabled: Boolean = true
    val incomingCalls = mutableListOf<String>()
    val outgoingCalls = mutableListOf<String>()
    val updatedNames = mutableMapOf<String, String?>()
    val dialingCalls = mutableListOf<String>()
    val activeCalls = mutableListOf<String>()
    val heldStates = mutableMapOf<String, Boolean>()
    val mutedStates = mutableMapOf<String, Boolean>()
    val disconnected = mutableMapOf<String, WireEndReason>()

    override fun registerPhoneAccount(config: WireTelecomConfig) {
        registeredConfig = config
    }

    override fun isPhoneAccountEnabled(): Boolean = phoneAccountEnabled

    override fun addNewIncomingCall(
        callId: String,
        handle: String,
        handleType: WireHandleType,
        displayName: String?,
        hasVideo: Boolean,
    ) {
        incomingCalls.add(callId)
    }

    override fun placeOutgoingCall(
        callId: String,
        handle: String,
        handleType: WireHandleType,
        displayName: String?,
        hasVideo: Boolean,
    ) {
        outgoingCalls.add(callId)
    }

    override fun updateConnection(
        callId: String,
        displayName: String?,
        handle: String?,
        hasVideo: Boolean?,
        supportsHolding: Boolean?,
    ) {
        updatedNames[callId] = displayName
    }

    override fun markConnectionDialing(callId: String) {
        dialingCalls.add(callId)
    }

    override fun markConnectionActive(callId: String) {
        activeCalls.add(callId)
    }

    override fun markConnectionHeld(callId: String, held: Boolean) {
        heldStates[callId] = held
    }

    override fun markConnectionMuted(callId: String, muted: Boolean) {
        mutedStates[callId] = muted
    }

    override fun disconnectConnection(callId: String, reason: WireEndReason) {
        disconnected[callId] = reason
    }
}

private class FakeNotificationPort : NotificationPort {
    var channelsEnsured = 0
    val incomingNotifications = mutableMapOf<String, String>()
    val ongoingNotifications = mutableMapOf<String, String>()
    var activeForegroundCallId: String? = null
    val cancelledNotifications = mutableListOf<String>()
    var stopForegroundCalls = 0

    override fun ensureChannels(config: WireTelecomConfig) {
        channelsEnsured++
    }

    override fun showIncomingCallNotification(
        callId: String,
        callerName: String,
        handle: String,
        hasVideo: Boolean,
    ) {
        ongoingNotifications.remove(callId)
        incomingNotifications[callId] = callerName
        activeForegroundCallId = callId
    }

    override fun showOngoingCallNotification(
        callId: String,
        callerName: String,
        handle: String,
        isHeld: Boolean,
        isMuted: Boolean,
    ) {
        incomingNotifications.remove(callId)
        ongoingNotifications[callId] = callerName
        activeForegroundCallId = callId
    }

    override fun cancelCallNotification(callId: String) {
        incomingNotifications.remove(callId)
        ongoingNotifications.remove(callId)
        cancelledNotifications.add(callId)
    }

    override fun stopForegroundIfIdle() {
        stopForegroundCalls++
    }
}

private class FakeAudioRouterPort : AudioRouterPort {
    private var routesListener: ((List<WireAudioRoute>, WireAudioRoute?) -> Unit)? = null
    private var focusListener: ((Boolean) -> Unit)? = null

    var focusAcquireCount = 0
    var focusAbandonCount = 0
    var routes = mutableListOf(
        WireAudioRoute("earpiece", "Earpiece", WireAudioRouteType.EARPIECE, true),
        WireAudioRoute("speaker", "Speaker", WireAudioRouteType.SPEAKER, false),
        WireAudioRoute("bt-1", "Car handsfree", WireAudioRouteType.BLUETOOTH, false),
    )

    override fun setOnRoutesChanged(listener: (List<WireAudioRoute>, WireAudioRoute?) -> Unit) {
        routesListener = listener
    }

    override fun setOnAudioFocusChanged(listener: (Boolean) -> Unit) {
        focusListener = listener
    }

    override fun acquireAudioFocus(): Boolean {
        focusAcquireCount++
        return true
    }

    override fun abandonAudioFocus() {
        focusAbandonCount++
    }

    override fun getAvailableRoutes(): List<WireAudioRoute> = routes.toList()

    override fun getCurrentRoute(): WireAudioRoute? = routes.firstOrNull { it.isCurrent }

    override fun selectRoute(routeId: String): Boolean {
        if (routes.none { it.id == routeId }) return false
        routes = routes.map { it.copy(isCurrent = it.id == routeId) }.toMutableList()
        return true
    }

    fun emitExternalFocusChange(active: Boolean) {
        focusListener?.invoke(active)
    }

    fun emitExternalRouteChange() {
        routesListener?.invoke(getAvailableRoutes(), getCurrentRoute())
    }
}

private class FakeProximityPort : ProximityPort {
    private var listener: ((Boolean) -> Unit)? = null
    var isEnabledState: Boolean = false

    override fun setOnProximityChanged(listener: (Boolean) -> Unit) {
        this.listener = listener
    }

    override fun setEnabled(enabled: Boolean) {
        isEnabledState = enabled
    }

    fun simulateNear(isNear: Boolean) {
        listener?.invoke(isNear)
    }
}

private class FakePermissionsPort : PermissionsPort {
    var notificationsGranted = true
    var fullScreenIntentGranted = false
    var bluetoothConnectGranted = true
    var batteryOptimizationRestricted = true
    var batterySettingsOpened = 0
    var fullScreenSettingsOpened = 0

    override fun getStatus(
        phoneAccountEnabled: Boolean,
        pushCompiledIn: Boolean,
    ): WirePermissionsStatus {
        return WirePermissionsStatus(
            notificationsGranted = notificationsGranted,
            fullScreenIntentGranted = fullScreenIntentGranted,
            bluetoothConnectGranted = bluetoothConnectGranted,
            batteryOptimizationRestricted = batteryOptimizationRestricted,
            phoneAccountEnabled = phoneAccountEnabled,
            pushCompiledIn = pushCompiledIn,
        )
    }

    override suspend fun requestPermissions(
        phoneAccountEnabled: Boolean,
        pushCompiledIn: Boolean,
    ): WirePermissionsStatus {
        notificationsGranted = true
        bluetoothConnectGranted = true
        return getStatus(phoneAccountEnabled, pushCompiledIn)
    }

    override fun openBatteryOptimizationSettings() {
        batterySettingsOpened++
    }

    override fun openFullScreenIntentSettings() {
        fullScreenSettingsOpened++
    }
}

private class FakePushBackend(
    override val isCompiledIn: Boolean,
    private val tokenToReturn: String? = null,
) : AndroidPushBackend {
    override fun fetchToken(onToken: (String?) -> Unit) {
        onToken(tokenToReturn)
    }
}

class TelecomCoordinatorTest {

    private fun createHarness(pushCompiledIn: Boolean = false, fcmToken: String? = null): TestHarness {
        val telecomPort = FakeTelecomPort()
        val notificationPort = FakeNotificationPort()
        val audioRouterPort = FakeAudioRouterPort()
        val proximityPort = FakeProximityPort()
        val permissionsPort = FakePermissionsPort()
        val pushBackend = FakePushBackend(pushCompiledIn, fcmToken)
        val coordinator = TelecomCoordinator(
            telecomPort = telecomPort,
            notificationPort = notificationPort,
            audioRouterPort = audioRouterPort,
            proximityPort = proximityPort,
            permissionsPort = permissionsPort,
            pushBackend = pushBackend,
        )
        return TestHarness(
            coordinator = coordinator,
            telecomPort = telecomPort,
            notificationPort = notificationPort,
            audioRouterPort = audioRouterPort,
            proximityPort = proximityPort,
            permissionsPort = permissionsPort,
        )
    }

    private data class TestHarness(
        val coordinator: TelecomCoordinator,
        val telecomPort: FakeTelecomPort,
        val notificationPort: FakeNotificationPort,
        val audioRouterPort: FakeAudioRouterPort,
        val proximityPort: FakeProximityPort,
        val permissionsPort: FakePermissionsPort,
    )

    @Test
    fun incomingCallLifecycleUpdatesDisplayNameAnswersAndCleansUpOnEnd() {
        val h = createHarness()
        val events = mutableListOf<TelecomEvent>()
        h.coordinator.attachEventSink(events::add)

        h.coordinator.reportIncomingCall(
            WireIncomingCallRequest(
                callId = "call-1",
                handle = "+493023125101",
                handleType = WireHandleType.PHONE_NUMBER,
                displayName = null,
                hasVideo = false,
                serverId = "pbx.example.org",
            ),
        )
        assertEquals(listOf("call-1"), h.telecomPort.incomingCalls)
        assertEquals("+493023125101", h.notificationPort.incomingNotifications["call-1"])

        h.coordinator.updateCall(
            WireCallUpdate(callId = "call-1", displayName = "Anna Weber, Fernhill IT"),
        )
        assertEquals("Anna Weber, Fernhill IT", h.telecomPort.updatedNames["call-1"])
        assertEquals("Anna Weber, Fernhill IT", h.notificationPort.incomingNotifications["call-1"])

        h.coordinator.onSystemAnswer("call-1")
        assertTrue(events.contains(TelecomEvent.CallAnswered("call-1")))
        assertEquals(1, h.audioRouterPort.focusAcquireCount)
        assertEquals("Anna Weber, Fernhill IT", h.notificationPort.ongoingNotifications["call-1"])

        h.coordinator.setProximityEnabled(true)
        assertTrue(h.proximityPort.isEnabledState)

        h.coordinator.endCall("call-1", WireEndReason.REMOTE_ENDED)
        assertEquals(WireEndReason.REMOTE_ENDED, h.telecomPort.disconnected["call-1"])
        assertFalse(h.proximityPort.isEnabledState)
        assertEquals(1, h.audioRouterPort.focusAbandonCount)
        assertEquals(1, h.notificationPort.stopForegroundCalls)
    }

    @Test
    fun twoCallsHoldFirstOnSecondAnswerSwapGroupAndRespectMaxCallGroups() {
        val h = createHarness()
        val events = mutableListOf<TelecomEvent>()
        h.coordinator.attachEventSink(events::add)

        h.coordinator.configure(
            WireTelecomConfig(
                appName = "NeoPBX",
                maxCallGroups = 1L,
                maxCallsPerCallGroup = 1L,
                supportsVideo = false,
                includesCallsInRecents = false,
                ringtoneSound = null,
                iconAssetName = null,
                provisionalCallerName = "Incoming call",
                carSupportEnabled = true,
            ),
        )
        assertEquals(false, h.telecomPort.registeredConfig?.includesCallsInRecents)

        h.coordinator.reportIncomingCall(
            WireIncomingCallRequest("c1", "+493023125101", WireHandleType.PHONE_NUMBER, "A", false, null),
        )
        assertFailsWith<TelecomError> {
            h.coordinator.reportIncomingCall(
                WireIncomingCallRequest("c2", "+493023125102", WireHandleType.PHONE_NUMBER, "B", false, null),
            )
        }

        h.coordinator.configure(
            WireTelecomConfig(
                appName = "NeoPBX",
                maxCallGroups = 2L,
                maxCallsPerCallGroup = 2L,
                supportsVideo = true,
                includesCallsInRecents = true,
                ringtoneSound = null,
                iconAssetName = null,
                provisionalCallerName = "Incoming call",
                carSupportEnabled = true,
            ),
        )
        h.coordinator.onSystemAnswer("c1")
        h.coordinator.reportIncomingCall(
            WireIncomingCallRequest("c2", "+493023125102", WireHandleType.PHONE_NUMBER, "B", false, null),
        )
        h.coordinator.onSystemAnswer("c2")

        assertEquals(true, h.telecomPort.heldStates["c1"])
        assertTrue(events.contains(TelecomEvent.CallHeld("c1", true)))
        assertTrue(events.contains(TelecomEvent.CallAnswered("c2")))
        assertTrue(events.contains(TelecomEvent.CallsSwapped("c2", "c1")))

        h.coordinator.swapCalls("c2", "c1")
        assertEquals(true, h.telecomPort.heldStates["c2"])
        assertEquals(false, h.telecomPort.heldStates["c1"])
        assertTrue(events.contains(TelecomEvent.CallsSwapped("c1", "c2")))

        h.coordinator.groupCalls("c1", "c2")
        assertTrue(events.contains(TelecomEvent.CallsGrouped("c1", "c2")))

        // Ending call 2 while call 1 remains active must re-promote call 1's ongoing notification.
        h.notificationPort.ongoingNotifications.clear()
        h.coordinator.onSystemDisconnect("c2", WireEndReason.REMOTE_ENDED)
        assertEquals("A", h.notificationPort.ongoingNotifications["c1"])
        assertTrue(h.notificationPort.cancelledNotifications.contains("c2"))
        assertEquals(0, h.notificationPort.stopForegroundCalls)
    }

    @Test
    fun lateShowIncomingCallUiDoesNotOverwriteAnsweredOrOutgoingNotification() {
        val h = createHarness()
        h.coordinator.reportIncomingCall(
            WireIncomingCallRequest("c1", "+493023125101", WireHandleType.PHONE_NUMBER, "Anna Weber", false, null),
        )
        h.coordinator.onSystemAnswer("c1")
        assertNull(h.notificationPort.incomingNotifications["c1"])
        assertEquals("Anna Weber", h.notificationPort.ongoingNotifications["c1"])

        // Android Telecom can deliver onShowIncomingCallUi after the call is already answered.
        h.coordinator.onShowIncomingCallUi("c1")
        assertNull(h.notificationPort.incomingNotifications["c1"])
        assertEquals("Anna Weber", h.notificationPort.ongoingNotifications["c1"])

        // Outgoing calls must also ignore onShowIncomingCallUi.
        h.coordinator.startOutgoingCall(
            WireOutgoingCallRequest("c2", "+493023125102", WireHandleType.PHONE_NUMBER, "Klara Hoffmann", false, null),
        )
        h.coordinator.onShowIncomingCallUi("c2")
        assertNull(h.notificationPort.incomingNotifications["c2"])
        assertEquals("Klara Hoffmann", h.notificationPort.ongoingNotifications["c2"])
    }

    @Test
    fun incomingConnectionFailureDefersOnlyWhenAnotherCallIsConnected() {
        val h = createHarness()
        h.coordinator.reportIncomingCall(
            WireIncomingCallRequest("c1", "+493023125101", WireHandleType.PHONE_NUMBER, "Anna Weber", false, null),
        )
        h.coordinator.reportIncomingCall(
            WireIncomingCallRequest("c2", "+493023125102", WireHandleType.PHONE_NUMBER, "Klara Hoffmann", false, null),
        )
        // Neither call is connected yet.
        assertFalse(h.coordinator.hasOtherConnectedCall("c2"))
        assertFalse(
            TelecomConnectionService.shouldDeferIncomingConnectionFailure(
                retryCount = 0,
                hasCall = h.coordinator.getCall("c2") != null,
                hasOtherConnectedCall = h.coordinator.hasOtherConnectedCall("c2"),
            ),
        )

        // Once c1 is answered (and even when held), a transient Telecom rejection of c2 defers.
        h.coordinator.onSystemAnswer("c1")
        assertTrue(h.coordinator.hasOtherConnectedCall("c2"))
        assertFalse(h.coordinator.hasOtherConnectedCall("c1"))
        assertTrue(
            TelecomConnectionService.shouldDeferIncomingConnectionFailure(
                retryCount = 0,
                hasCall = h.coordinator.getCall("c2") != null,
                hasOtherConnectedCall = h.coordinator.hasOtherConnectedCall("c2"),
            ),
        )
        h.coordinator.setHeld("c1", true)
        assertTrue(h.coordinator.hasOtherConnectedCall("c2"))

        // Exhausted retries or ended calls must not defer.
        assertFalse(
            TelecomConnectionService.shouldDeferIncomingConnectionFailure(
                retryCount = 2,
                hasCall = true,
                hasOtherConnectedCall = true,
            ),
        )
        assertFalse(
            TelecomConnectionService.shouldDeferIncomingConnectionFailure(
                retryCount = 0,
                hasCall = false,
                hasOtherConnectedCall = true,
            ),
        )
    }

    @Test
    fun systemHoldEchoOnAlreadyHeldCallDoesNotClobberActiveCallNotification() {
        val h = createHarness()
        val events = mutableListOf<TelecomEvent>()
        h.coordinator.attachEventSink(events::add)

        h.coordinator.reportIncomingCall(
            WireIncomingCallRequest("c1", "+493023125101", WireHandleType.PHONE_NUMBER, "Anna Weber", false, null),
        )
        h.coordinator.onSystemAnswer("c1")
        h.coordinator.reportIncomingCall(
            WireIncomingCallRequest("c2", "+493023125102", WireHandleType.PHONE_NUMBER, "Klara Hoffmann", false, null),
        )
        h.coordinator.onSystemAnswer("c2")
        assertEquals("c2", h.notificationPort.activeForegroundCallId)

        val holdEventsBefore = events.count { it == TelecomEvent.CallHeld("c1", true) }
        // Android Telecom invokes Connection.onHold() on c1 after c2 becomes active.
        h.coordinator.onSystemHold("c1", true)
        assertEquals(holdEventsBefore, events.count { it == TelecomEvent.CallHeld("c1", true) })
        assertEquals("c2", h.notificationPort.activeForegroundCallId)

        // Holding an active call while another call is active must keep the active call in foreground.
        h.coordinator.groupCalls("c1", "c2")
        h.coordinator.setHeld("c1", true)
        assertEquals("c2", h.notificationPort.activeForegroundCallId)
    }

    @Test
    fun otherAppCallHoldFocusLossAndResumeAreHandledCleanly() {
        val h = createHarness()
        val events = mutableListOf<TelecomEvent>()
        h.coordinator.attachEventSink(events::add)

        h.coordinator.startOutgoingCall(
            WireOutgoingCallRequest("c1", "+493023125103", WireHandleType.PHONE_NUMBER, "Fernhill IT", false, null),
        )
        h.coordinator.reportOutgoingCallConnecting("c1")
        h.coordinator.reportCallConnected("c1")
        assertEquals(1, h.audioRouterPort.focusAcquireCount)

        // App-initiated hold and mute emit events matching iOS CallKit parity.
        h.coordinator.setMuted("c1", true)
        assertTrue(events.contains(TelecomEvent.CallMuted("c1", true)))

        // Cellular or other VoIP call asks Telecom to hold our call and takes audio focus.
        h.coordinator.onSystemHold("c1", true)
        h.audioRouterPort.emitExternalFocusChange(false)
        assertTrue(events.contains(TelecomEvent.CallHeld("c1", true)))
        assertTrue(events.contains(TelecomEvent.AudioSessionStateChanged(false)))

        // Cellular call ends and our call resumes: audio focus must be re-acquired.
        h.coordinator.onSystemHold("c1", false)
        assertEquals(2, h.audioRouterPort.focusAcquireCount)
        assertTrue(events.contains(TelecomEvent.CallHeld("c1", false)))

        // Cellular or other VoIP call asks Telecom to end our call ("end and accept").
        h.coordinator.onSystemDisconnect("c1", WireEndReason.LOCAL_ENDED)
        assertTrue(events.contains(TelecomEvent.CallEnded("c1", WireEndReason.LOCAL_ENDED)))
        assertTrue(h.coordinator.activeCallIds().isEmpty())
    }

    @Test
    fun pushDataMessageWakesCallAndEndedElsewhereCancelsIt() {
        val h = createHarness()
        val events = mutableListOf<TelecomEvent>()

        // Buffer events while Flutter is detached, then flush on attach.
        h.coordinator.handleFcmDataMessage(
            mapOf(
                "handle" to "opaque-77",
                "server_id" to "pbx.example.org",
                "kind" to "incoming_call",
            ),
        )
        assertEquals(1, h.telecomPort.incomingCalls.size)
        val provisionalCallId = h.telecomPort.incomingCalls.single()
        assertEquals("Incoming call", h.notificationPort.incomingNotifications[provisionalCallId])

        h.coordinator.attachEventSink(events::add)
        val wakeEvent = events.filterIsInstance<TelecomEvent.PushWakeReceived>().single()
        assertEquals(provisionalCallId, wakeEvent.provisionalCallId)
        assertEquals("opaque-77", wakeEvent.payload.handle)

        h.coordinator.updateCall(WireCallUpdate(callId = provisionalCallId, displayName = "Anna Weber"))

        // Duplicate incoming push for the same active call must not overwrite displayName or add a 2nd connection.
        h.coordinator.handleFcmDataMessage(
            mapOf(
                "handle" to "opaque-77",
                "server_id" to "pbx.example.org",
                "kind" to "incoming_call",
            ),
        )
        assertEquals(1, h.telecomPort.incomingCalls.size)
        assertEquals("Anna Weber", h.coordinator.getCall(provisionalCallId)?.displayName)

        // When call limit is reached, an extra FCM push must not throw uncaught TelecomError.
        h.coordinator.configure(
            WireTelecomConfig("NeoPBX", 1L, 1L, true, true, null, null, "Incoming call", true),
        )
        h.coordinator.handleFcmDataMessage(
            mapOf(
                "handle" to "opaque-overflow",
                "server_id" to "pbx.example.org",
                "kind" to "incoming_call",
                "call_id" to "overflow-call",
            ),
        )
        assertTrue(events.contains(TelecomEvent.CallEnded("overflow-call", WireEndReason.FAILED)))
        assertEquals(listOf(provisionalCallId), h.coordinator.activeCallIds())

        h.coordinator.handleFcmDataMessage(
            mapOf(
                "handle" to "opaque-77",
                "server_id" to "pbx.example.org",
                "kind" to "ended_elsewhere",
            ),
        )
        assertEquals(
            WireEndReason.ANSWERED_ELSEWHERE,
            h.telecomPort.disconnected[provisionalCallId],
        )
        assertTrue(
            events.contains(
                TelecomEvent.CallEnded(provisionalCallId, WireEndReason.ANSWERED_ELSEWHERE),
            ),
        )
        assertNull(h.notificationPort.incomingNotifications[provisionalCallId])
    }

    @Test
    fun pushParserIgnoresMalformedPayloadAndHandlesAlreadyEnded() {
        assertNull(PushMessageParser.parse(mapOf("server_id" to "pbx.example.org")))
        assertNull(PushMessageParser.parse(mapOf("handle" to "   \r\n  ")))

        val parsed = PushMessageParser.parse(
            mapOf(
                "handle" to "  opaque-gone\r\n ",
                "server_id" to " pbx.example.org ",
                "kind" to "call",
                "already_ended" to "true",
                "call_id" to "gone-1",
            ),
        )
        assertNotNull(parsed)
        assertEquals("opaque-gone", parsed.handle)
        assertEquals("pbx.example.org", parsed.serverId)
        assertEquals(WirePushWakeKind.INCOMING_CALL, parsed.kind)
        assertTrue(parsed.alreadyEnded)

        val h = createHarness()
        val events = mutableListOf<TelecomEvent>()
        h.coordinator.attachEventSink(events::add)
        h.coordinator.simulatePush(parsed)

        assertTrue(h.telecomPort.incomingCalls.isEmpty())
        assertTrue(
            events.contains(TelecomEvent.CallEnded("gone-1", WireEndReason.ANSWERED_ELSEWHERE)),
        )
    }

    @Test
    fun audioRoutesSelectionMappingAndBatteryPermissionsWork() = runTest {
        val h = createHarness(pushCompiledIn = false)
        val events = mutableListOf<TelecomEvent>()
        h.coordinator.attachEventSink(events::add)

        h.coordinator.setAudioRoute("speaker")
        assertEquals("speaker", h.coordinator.getCurrentAudioRoute()?.id)
        assertTrue(events.any { it is TelecomEvent.AudioRoutesChanged })

        assertFailsWith<TelecomError> {
            h.coordinator.setAudioRoute("unknown-device")
        }

        assertEquals(
            WireAudioRouteType.EARPIECE,
            AndroidAudioRouter.mapDeviceType(AudioDeviceInfo.TYPE_BUILTIN_EARPIECE, inCarMode = false),
        )
        assertEquals(
            WireAudioRouteType.SPEAKER,
            AndroidAudioRouter.mapDeviceType(AudioDeviceInfo.TYPE_BUILTIN_SPEAKER, inCarMode = false),
        )
        assertEquals(
            WireAudioRouteType.BLUETOOTH,
            AndroidAudioRouter.mapDeviceType(AudioDeviceInfo.TYPE_BLUETOOTH_SCO, inCarMode = false),
        )
        assertEquals(
            WireAudioRouteType.WIRED,
            AndroidAudioRouter.mapDeviceType(AudioDeviceInfo.TYPE_WIRED_HEADSET, inCarMode = false),
        )
        assertEquals(
            WireAudioRouteType.CAR,
            AndroidAudioRouter.mapDeviceType(AudioDeviceInfo.TYPE_BLUETOOTH_SCO, inCarMode = true),
        )
        assertEquals(
            WireAudioRouteType.CAR,
            AndroidAudioRouter.mapDeviceType(AudioDeviceInfo.TYPE_BUS, inCarMode = false),
        )

        val tokens = h.coordinator.registerForPush()
        assertFalse(tokens.pushCompiledIn)
        assertNull(tokens.fcmToken)

        val perms = h.coordinator.getPermissionsStatus()
        assertTrue(perms.batteryOptimizationRestricted)
        assertFalse(perms.fullScreenIntentGranted)
        assertFalse(perms.pushCompiledIn)

        h.coordinator.openBatteryOptimizationSettings()
        h.coordinator.openFullScreenIntentSettings()
        assertEquals(1, h.permissionsPort.batterySettingsOpened)
        assertEquals(1, h.permissionsPort.fullScreenSettingsOpened)

        assertEquals(DisconnectCause.REMOTE, TelecomCallConnection.mapDisconnectCause(WireEndReason.REMOTE_ENDED))
        assertEquals(DisconnectCause.ANSWERED_ELSEWHERE, TelecomCallConnection.mapDisconnectCause(WireEndReason.ANSWERED_ELSEWHERE))
        assertEquals(DisconnectCause.REJECTED, TelecomCallConnection.mapDisconnectCause(WireEndReason.DECLINED))
        assertEquals(DisconnectCause.MISSED, TelecomCallConnection.mapDisconnectCause(WireEndReason.UNANSWERED))
        assertEquals(DisconnectCause.ERROR, TelecomCallConnection.mapDisconnectCause(WireEndReason.FAILED))
    }
}
