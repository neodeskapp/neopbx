package org.neopbx.telecom

import java.util.UUID

/** State of a call tracked by [TelecomCoordinator]. */
data class ManagedCall(
    val callId: String,
    var handle: String,
    var handleType: WireHandleType,
    var displayName: String?,
    var hasVideo: Boolean,
    val serverId: String?,
    val isOutgoing: Boolean,
    var isConnected: Boolean = false,
    var isHeld: Boolean = false,
    var isMuted: Boolean = false,
    var groupWithCallId: String? = null,
) {
    fun resolvedDisplayName(fallback: String): String {
        val name = displayName?.trim()
        if (!name.isNullOrEmpty()) return name
        val cleanHandle = handle.trim()
        if (cleanHandle.isNotEmpty()) return cleanHandle
        return fallback
    }
}

/**
 * Coordinates Android Telecom connections, full-screen call notifications, audio focus/routes,
 * proximity wake lock, push wake payloads and event buffering.
 */
class TelecomCoordinator(
    private val telecomPort: TelecomPlatformPort,
    private val notificationPort: NotificationPort,
    private val audioRouterPort: AudioRouterPort,
    private val proximityPort: ProximityPort,
    private val permissionsPort: PermissionsPort,
    private val pushBackend: AndroidPushBackend,
) {
    private val lock = Any()
    private val notificationSyncLock = Any()
    private val calls = LinkedHashMap<String, ManagedCall>()
    private val pushKeyToCallId = LinkedHashMap<String, String>()
    private val bufferedEvents = ArrayList<TelecomEvent>()

    private var config = WireTelecomConfig(
        appName = "NeoPBX",
        maxCallGroups = 2L,
        maxCallsPerCallGroup = 2L,
        supportsVideo = true,
        includesCallsInRecents = true,
        ringtoneSound = null,
        iconAssetName = null,
        provisionalCallerName = "Incoming call",
        carSupportEnabled = true,
    )

    private var eventSink: ((TelecomEvent) -> Unit)? = null
    private var activeSinkId: UUID? = null
    private val callStateListeners = LinkedHashMap<UUID, (String, ManagedCall?) -> Unit>()
    private var fcmToken: String? = null
    private var audioFocusHeld: Boolean = false

    init {
        audioRouterPort.setOnRoutesChanged { routes, current ->
            emit(TelecomEvent.AudioRoutesChanged(routes, current))
        }
        audioRouterPort.setOnAudioFocusChanged { active ->
            synchronized(lock) {
                audioFocusHeld = active
            }
            emit(TelecomEvent.AudioSessionStateChanged(active))
        }
        proximityPort.setOnProximityChanged { isNear ->
            emit(TelecomEvent.ProximityChanged(isNear))
        }
    }

    fun attachEventSink(sink: (TelecomEvent) -> Unit): UUID {
        val sinkId = UUID.randomUUID()
        val pending: List<TelecomEvent>
        synchronized(lock) {
            activeSinkId = sinkId
            eventSink = sink
            pending = ArrayList(bufferedEvents)
            bufferedEvents.clear()
        }
        for (event in pending) {
            sink(event)
        }
        return sinkId
    }

    fun detachEventSink(sinkId: UUID? = null) {
        synchronized(lock) {
            if (sinkId != null && activeSinkId != sinkId) {
                return
            }
            activeSinkId = null
            eventSink = null
        }
    }

    fun rebufferEventsAtFront(events: List<TelecomEvent>) {
        if (events.isEmpty()) return
        synchronized(lock) {
            bufferedEvents.addAll(0, events)
        }
    }

    fun addCallStateListener(listener: (String, ManagedCall?) -> Unit): UUID {
        val id = UUID.randomUUID()
        synchronized(lock) {
            callStateListeners[id] = listener
        }
        return id
    }

    fun removeCallStateListener(id: UUID) {
        synchronized(lock) {
            callStateListeners.remove(id)
        }
    }

    fun activeCallIds(): List<String> = synchronized(lock) { calls.keys.toList() }

    fun getCall(callId: String): ManagedCall? = synchronized(lock) { calls[callId]?.copy() }

    fun hasOtherConnectedCall(excludingCallId: String): Boolean = synchronized(lock) {
        calls.values.any { it.callId != excludingCallId && it.isConnected }
    }

    fun currentConfig(): WireTelecomConfig = synchronized(lock) { config }

    fun configure(newConfig: WireTelecomConfig) {
        synchronized(lock) {
            config = newConfig
        }
        notificationPort.ensureChannels(newConfig)
        telecomPort.registerPhoneAccount(newConfig)
    }

    fun reportIncomingCall(request: WireIncomingCallRequest) {
        synchronized(lock) {
            ensureCapacityLocked(request.callId)
            val call = ManagedCall(
                callId = request.callId,
                handle = request.handle,
                handleType = request.handleType,
                displayName = request.displayName,
                hasVideo = request.hasVideo,
                serverId = request.serverId,
                isOutgoing = false,
            )
            calls[request.callId] = call
        }
        notificationPort.ensureChannels(currentConfig())
        telecomPort.addNewIncomingCall(
            callId = request.callId,
            handle = request.handle,
            handleType = request.handleType,
            displayName = request.displayName,
            hasVideo = request.hasVideo,
        )
        // Post incoming call notification immediately so locked screens and emulators show it even
        // if TelecomConnectionService delays onShowIncomingCallUi.
        syncForegroundNotification(preferredCallId = request.callId)
    }

    fun startOutgoingCall(request: WireOutgoingCallRequest) {
        val callsToHold = mutableListOf<String>()
        synchronized(lock) {
            ensureCapacityLocked(request.callId)
            for (existing in calls.values) {
                if (!existing.isHeld && existing.isConnected) {
                    existing.isHeld = true
                    callsToHold.add(existing.callId)
                }
            }
            val call = ManagedCall(
                callId = request.callId,
                handle = request.handle,
                handleType = request.handleType,
                displayName = request.displayName,
                hasVideo = request.hasVideo,
                serverId = request.serverId,
                isOutgoing = true,
            )
            calls[request.callId] = call
        }

        for (heldId in callsToHold) {
            telecomPort.markConnectionHeld(heldId, true)
            emit(TelecomEvent.CallHeld(heldId, true))
        }

        acquireAudioFocusIfNeeded()
        notificationPort.ensureChannels(currentConfig())
        telecomPort.placeOutgoingCall(
            callId = request.callId,
            handle = request.handle,
            handleType = request.handleType,
            displayName = request.displayName,
            hasVideo = request.hasVideo,
        )
        syncForegroundNotification(preferredCallId = request.callId)
    }

    fun updateCall(update: WireCallUpdate) {
        val snapshot: ManagedCall
        synchronized(lock) {
            val call = calls[update.callId]
                ?: throw TelecomError("call_not_found", "No active call with id ${update.callId}")
            update.displayName?.let { call.displayName = it }
            update.handle?.let { call.handle = it }
            update.handleType?.let { call.handleType = it }
            update.hasVideo?.let { call.hasVideo = it }
            snapshot = call.copy()
        }

        telecomPort.updateConnection(
            callId = snapshot.callId,
            displayName = snapshot.displayName,
            handle = snapshot.handle,
            hasVideo = snapshot.hasVideo,
            supportsHolding = update.supportsHolding,
        )
        syncForegroundNotification(preferredCallId = snapshot.callId)
        notifyCallStateChanged(snapshot.callId, snapshot)
    }

    fun reportOutgoingCallConnecting(callId: String) {
        synchronized(lock) {
            requireCallLocked(callId)
        }
        telecomPort.markConnectionDialing(callId)
    }

    fun reportCallConnected(callId: String) {
        val snapshot: ManagedCall
        synchronized(lock) {
            val call = requireCallLocked(callId)
            call.isConnected = true
            call.isHeld = false
            snapshot = call.copy()
        }
        acquireAudioFocusIfNeeded()
        telecomPort.markConnectionActive(callId)
        syncForegroundNotification(preferredCallId = snapshot.callId)
        notifyCallStateChanged(snapshot.callId, snapshot)
    }

    fun setHeld(callId: String, held: Boolean) {
        synchronized(lock) {
            val call = requireCallLocked(callId)
            call.isHeld = held
        }
        if (!held) {
            acquireAudioFocusIfNeeded()
        }
        telecomPort.markConnectionHeld(callId, held)
        syncForegroundNotification(preferredCallId = if (held) null else callId)
        emit(TelecomEvent.CallHeld(callId, held))
    }

    fun setMuted(callId: String, muted: Boolean) {
        synchronized(lock) {
            val call = requireCallLocked(callId)
            call.isMuted = muted
        }
        telecomPort.markConnectionMuted(callId, muted)
        syncForegroundNotification(preferredCallId = callId)
        emit(TelecomEvent.CallMuted(callId, muted))
    }

    fun swapCalls(activeCallId: String, heldCallId: String) {
        val newHeldSnapshot: ManagedCall
        val newActiveSnapshot: ManagedCall
        synchronized(lock) {
            val active = requireCallLocked(activeCallId)
            val held = requireCallLocked(heldCallId)
            active.isHeld = true
            held.isHeld = false
            held.isConnected = true
            newHeldSnapshot = active.copy()
            newActiveSnapshot = held.copy()
        }
        telecomPort.markConnectionHeld(activeCallId, true)
        telecomPort.markConnectionHeld(heldCallId, false)
        syncForegroundNotification(preferredCallId = newActiveSnapshot.callId)
        emit(TelecomEvent.CallHeld(newHeldSnapshot.callId, true))
        emit(TelecomEvent.CallHeld(newActiveSnapshot.callId, false))
        emit(
            TelecomEvent.CallsSwapped(
                activeCallId = newActiveSnapshot.callId,
                heldCallId = newHeldSnapshot.callId,
            ),
        )
    }

    fun groupCalls(callId: String, groupWithCallId: String) {
        synchronized(lock) {
            val first = requireCallLocked(callId)
            val second = requireCallLocked(groupWithCallId)
            first.groupWithCallId = groupWithCallId
            second.groupWithCallId = callId
            first.isHeld = false
            second.isHeld = false
        }
        telecomPort.markConnectionActive(callId)
        telecomPort.markConnectionActive(groupWithCallId)
        emit(TelecomEvent.CallsGrouped(callId, groupWithCallId))
    }

    fun endCall(callId: String, reason: WireEndReason) {
        val removed = synchronized(lock) {
            removeCallLocked(callId)
        } ?: return

        telecomPort.disconnectConnection(removed.callId, reason)
        syncForegroundNotification(cancelledCallId = removed.callId)
        notifyCallStateChanged(removed.callId, null)
        cleanupIfIdle()
    }

    // --- System / ConnectionService / Notification Action Callbacks ---

    fun onShowIncomingCallUi(callId: String) {
        synchronized(notificationSyncLock) {
            val snapshot: ManagedCall
            val fallback: String
            synchronized(lock) {
                val call = calls[callId] ?: return
                if (call.isConnected || call.isOutgoing) return
                snapshot = call.copy()
                fallback = config.provisionalCallerName
            }
            notificationPort.showIncomingCallNotification(
                callId = snapshot.callId,
                callerName = snapshot.resolvedDisplayName(fallback),
                handle = snapshot.handle,
                hasVideo = snapshot.hasVideo,
            )
        }
    }

    fun onSystemAnswer(callId: String) {
        val callsToHold = mutableListOf<String>()
        val snapshot: ManagedCall
        synchronized(lock) {
            val call = calls[callId] ?: return
            for (other in calls.values) {
                if (other.callId != callId && !other.isHeld && other.isConnected) {
                    other.isHeld = true
                    callsToHold.add(other.callId)
                }
            }
            call.isConnected = true
            call.isHeld = false
            snapshot = call.copy()
        }

        for (heldId in callsToHold) {
            telecomPort.markConnectionHeld(heldId, true)
            emit(TelecomEvent.CallHeld(heldId, true))
        }

        acquireAudioFocusIfNeeded()
        telecomPort.markConnectionActive(callId)
        syncForegroundNotification(preferredCallId = snapshot.callId)
        notifyCallStateChanged(callId, snapshot)
        emit(TelecomEvent.CallAnswered(callId))
        if (callsToHold.size == 1) {
            emit(TelecomEvent.CallsSwapped(activeCallId = callId, heldCallId = callsToHold[0]))
        }
    }

    fun onSystemDecline(callId: String) {
        val removed = synchronized(lock) {
            removeCallLocked(callId)
        } ?: return

        telecomPort.disconnectConnection(removed.callId, WireEndReason.DECLINED)
        syncForegroundNotification(cancelledCallId = removed.callId)
        notifyCallStateChanged(removed.callId, null)
        emit(TelecomEvent.CallEnded(removed.callId, WireEndReason.DECLINED))
        cleanupIfIdle()
    }

    fun onSystemDisconnect(callId: String, reason: WireEndReason = WireEndReason.LOCAL_ENDED) {
        val removed = synchronized(lock) {
            removeCallLocked(callId)
        } ?: return

        telecomPort.disconnectConnection(removed.callId, reason)
        syncForegroundNotification(cancelledCallId = removed.callId)
        notifyCallStateChanged(removed.callId, null)
        emit(TelecomEvent.CallEnded(removed.callId, reason))
        cleanupIfIdle()
    }

    fun onSystemHold(callId: String, held: Boolean) {
        synchronized(lock) {
            val call = calls[callId] ?: return
            if (call.isHeld == held) return
            call.isHeld = held
        }
        if (!held) {
            acquireAudioFocusIfNeeded()
        }
        telecomPort.markConnectionHeld(callId, held)
        syncForegroundNotification(preferredCallId = if (held) null else callId)
        emit(TelecomEvent.CallHeld(callId, held))
    }

    fun onSystemMute(callId: String, muted: Boolean) {
        synchronized(lock) {
            val call = calls[callId] ?: return
            if (call.isMuted == muted) return
            call.isMuted = muted
        }
        emit(TelecomEvent.CallMuted(callId, muted))
    }

    fun onSystemDtmf(callId: String, digits: String) {
        synchronized(lock) {
            if (!calls.containsKey(callId)) return
        }
        emit(TelecomEvent.CallDtmf(callId, digits))
    }

    fun onSystemOutgoingCallCreated(callId: String, handle: String, hasVideo: Boolean) {
        val isNew: Boolean
        synchronized(lock) {
            if (calls.containsKey(callId)) {
                isNew = false
            } else {
                calls[callId] = ManagedCall(
                    callId = callId,
                    handle = handle,
                    handleType = WireHandleType.PHONE_NUMBER,
                    displayName = null,
                    hasVideo = hasVideo,
                    serverId = null,
                    isOutgoing = true,
                )
                isNew = true
            }
        }
        if (isNew) {
            emit(TelecomEvent.OutgoingCallStarted(callId, handle, hasVideo))
        }
    }

    fun onSystemConnectionFailed(callId: String) {
        val removed = synchronized(lock) {
            removeCallLocked(callId)
        } ?: return

        syncForegroundNotification(cancelledCallId = removed.callId)
        notifyCallStateChanged(removed.callId, null)
        emit(TelecomEvent.CallEnded(removed.callId, WireEndReason.FAILED))
        cleanupIfIdle()
    }

    // --- Audio and Proximity ---

    fun getAudioRoutes(): List<WireAudioRoute> = audioRouterPort.getAvailableRoutes()

    fun getCurrentAudioRoute(): WireAudioRoute? = audioRouterPort.getCurrentRoute()

    fun setAudioRoute(routeId: String) {
        val selected = audioRouterPort.selectRoute(routeId)
        if (!selected) {
            throw TelecomError("route_not_found", "Unknown audio route $routeId")
        }
        emit(
            TelecomEvent.AudioRoutesChanged(
                routes = audioRouterPort.getAvailableRoutes(),
                current = audioRouterPort.getCurrentRoute(),
            ),
        )
    }

    fun setProximityEnabled(enabled: Boolean) {
        proximityPort.setEnabled(enabled)
    }

    // --- Push and Permissions ---

    fun registerForPush(): WirePushTokens {
        if (pushBackend.isCompiledIn) {
            pushBackend.fetchToken { token ->
                synchronized(lock) {
                    fcmToken = token
                }
                emit(TelecomEvent.PushTokensChanged(currentPushTokens()))
            }
        }
        val tokens = currentPushTokens()
        emit(TelecomEvent.PushTokensChanged(tokens))
        return tokens
    }

    fun onNewFcmToken(token: String?) {
        synchronized(lock) {
            fcmToken = token
        }
        emit(TelecomEvent.PushTokensChanged(currentPushTokens()))
    }

    fun handleFcmDataMessage(data: Map<String, String>) {
        val payload = PushMessageParser.parse(data) ?: return
        handlePushPayload(payload)
    }

    fun simulatePush(payload: WirePushWakePayload) {
        handlePushPayload(payload)
    }

    fun handlePushPayload(payload: WirePushWakePayload) {
        val key = "${payload.serverId}:${payload.handle}"
        when (payload.kind) {
            WirePushWakeKind.INCOMING_CALL -> {
                val existingCallId = synchronized(lock) {
                    val byId = payload.callId?.takeIf { calls.containsKey(it) }
                    val byKey = pushKeyToCallId[key]?.takeIf { calls.containsKey(it) }
                    byId ?: byKey
                }
                if (existingCallId != null) {
                    emit(TelecomEvent.PushWakeReceived(payload, existingCallId))
                    return
                }

                val callId = payload.callId ?: UUID.randomUUID().toString()
                if (payload.alreadyEnded) {
                    emit(TelecomEvent.CallEnded(callId, WireEndReason.ANSWERED_ELSEWHERE))
                    emit(TelecomEvent.PushWakeReceived(payload, callId))
                    return
                }

                val provisionalName: String
                val atCapacity: Boolean
                synchronized(lock) {
                    val limit = config.maxCallGroups.toInt().coerceIn(1, 2)
                    atCapacity = calls.size >= limit
                    provisionalName = config.provisionalCallerName
                    if (!atCapacity) {
                        pushKeyToCallId[key] = callId
                    }
                }
                if (atCapacity) {
                    emit(TelecomEvent.CallEnded(callId, WireEndReason.FAILED))
                    emit(TelecomEvent.PushWakeReceived(payload, callId))
                    return
                }

                reportIncomingCall(
                    WireIncomingCallRequest(
                        callId = callId,
                        handle = payload.handle,
                        handleType = WireHandleType.GENERIC,
                        displayName = provisionalName,
                        hasVideo = payload.hasVideo,
                        serverId = payload.serverId,
                    ),
                )
                emit(TelecomEvent.PushWakeReceived(payload, callId))
            }

            WirePushWakeKind.CALL_ENDED_ELSEWHERE -> {
                val existingId = synchronized(lock) {
                    payload.callId ?: pushKeyToCallId.remove(key)
                }
                if (existingId != null) {
                    onSystemDisconnect(existingId, WireEndReason.ANSWERED_ELSEWHERE)
                }
                emit(TelecomEvent.PushWakeReceived(payload, existingId))
            }

            WirePushWakeKind.ALERT -> {
                emit(TelecomEvent.PushWakeReceived(payload, null))
            }
        }
    }

    fun getPermissionsStatus(): WirePermissionsStatus {
        return permissionsPort.getStatus(
            phoneAccountEnabled = telecomPort.isPhoneAccountEnabled(),
            pushCompiledIn = pushBackend.isCompiledIn,
        )
    }

    suspend fun requestPermissions(): WirePermissionsStatus {
        return permissionsPort.requestPermissions(
            phoneAccountEnabled = telecomPort.isPhoneAccountEnabled(),
            pushCompiledIn = pushBackend.isCompiledIn,
        )
    }

    fun openBatteryOptimizationSettings() {
        permissionsPort.openBatteryOptimizationSettings()
    }

    fun openFullScreenIntentSettings() {
        permissionsPort.openFullScreenIntentSettings()
    }

    // --- Internal Helpers ---

    private fun currentPushTokens(): WirePushTokens = synchronized(lock) {
        WirePushTokens(
            voipToken = null,
            alertToken = null,
            fcmToken = if (pushBackend.isCompiledIn) fcmToken else null,
            pushCompiledIn = pushBackend.isCompiledIn,
        )
    }

    private fun ensureCapacityLocked(excludingCallId: String) {
        val limit = config.maxCallGroups.toInt().coerceIn(1, 2)
        val count = calls.keys.count { it != excludingCallId }
        if (count >= limit) {
            throw TelecomError("call_limit_reached", "Maximum of $limit active call group(s) reached")
        }
    }

    private fun requireCallLocked(callId: String): ManagedCall {
        return calls[callId]
            ?: throw TelecomError("call_not_found", "No active call with id $callId")
    }

    private fun syncForegroundNotification(
        preferredCallId: String? = null,
        cancelledCallId: String? = null,
    ) {
        synchronized(notificationSyncLock) {
            val foreground: ManagedCall?
            val fallback: String
            synchronized(lock) {
                foreground = pickForegroundCallLocked(preferredCallId)
                fallback = config.provisionalCallerName
            }
            if (foreground != null) {
                refreshCallNotification(foreground, fallback)
            }
            if (cancelledCallId != null) {
                val stillActive = synchronized(lock) { calls.containsKey(cancelledCallId) }
                if (!stillActive) {
                    notificationPort.cancelCallNotification(cancelledCallId)
                }
            }
        }
    }

    private fun pickForegroundCallLocked(preferredCallId: String? = null): ManagedCall? {
        val preferred = preferredCallId?.let { calls[it] }
        val ringing = preferred?.takeIf { !it.isOutgoing && !it.isConnected }
            ?: calls.values.firstOrNull { !it.isOutgoing && !it.isConnected }
        if (ringing != null) return ringing.copy()

        val active = preferred?.takeIf { it.isConnected && !it.isHeld }
            ?: calls.values.firstOrNull { it.isConnected && !it.isHeld }
        if (active != null) return active.copy()

        val dialing = preferred?.takeIf { it.isOutgoing && !it.isConnected }
            ?: calls.values.firstOrNull { it.isOutgoing && !it.isConnected }
        if (dialing != null) return dialing.copy()

        return (preferred ?: calls.values.firstOrNull())?.copy()
    }

    private fun refreshCallNotification(snapshot: ManagedCall, fallback: String) {
        val callerName = snapshot.resolvedDisplayName(fallback)
        if (!snapshot.isOutgoing && !snapshot.isConnected) {
            notificationPort.showIncomingCallNotification(
                callId = snapshot.callId,
                callerName = callerName,
                handle = snapshot.handle,
                hasVideo = snapshot.hasVideo,
            )
        } else {
            notificationPort.showOngoingCallNotification(
                callId = snapshot.callId,
                callerName = callerName,
                handle = snapshot.handle,
                isHeld = snapshot.isHeld,
                isMuted = snapshot.isMuted,
            )
        }
    }

    private fun notifyCallStateChanged(callId: String, snapshot: ManagedCall?) {
        val listeners = synchronized(lock) { callStateListeners.values.toList() }
        for (listener in listeners) {
            listener(callId, snapshot)
        }
    }

    private fun removeCallLocked(callId: String): ManagedCall? {
        val removed = calls.remove(callId)
        val keysToRemove = pushKeyToCallId.filterValues { it == callId }.keys
        for (k in keysToRemove) {
            pushKeyToCallId.remove(k)
        }
        return removed
    }

    private fun acquireAudioFocusIfNeeded() {
        val shouldAcquire = synchronized(lock) { !audioFocusHeld }
        if (shouldAcquire) {
            val granted = audioRouterPort.acquireAudioFocus()
            if (granted) {
                synchronized(lock) { audioFocusHeld = true }
                emit(TelecomEvent.AudioSessionStateChanged(true))
            }
        }
    }

    private fun cleanupIfIdle() {
        val isIdle: Boolean
        val hadFocus: Boolean
        synchronized(notificationSyncLock) {
            synchronized(lock) {
                isIdle = calls.isEmpty()
                hadFocus = audioFocusHeld
                if (isIdle) {
                    audioFocusHeld = false
                }
            }
            if (isIdle) {
                notificationPort.stopForegroundIfIdle()
            }
        }
        if (isIdle) {
            proximityPort.setEnabled(false)
            if (hadFocus) {
                audioRouterPort.abandonAudioFocus()
                emit(TelecomEvent.AudioSessionStateChanged(false))
            }
        }
    }

    private fun emit(event: TelecomEvent) {
        val sink = synchronized(lock) {
            val current = eventSink
            if (current == null) {
                bufferedEvents.add(event)
            }
            current
        }
        sink?.invoke(event)
    }
}
