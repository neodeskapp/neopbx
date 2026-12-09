package org.neopbx.neopbx_car

import android.content.Context
import java.util.concurrent.CopyOnWriteArraySet

/**
 * Sends what the driver asks for to Dart while a Flutter engine is attached.
 */
interface CarActionDispatcher {
    fun dispatchCallRequest(request: WireCallRequest)
    fun dispatchAction(request: WireCarActionRequest)
    fun dispatchDrivingState(state: WireDrivingState)
}

/**
 * How the car starts the app's Flutter engine when the car connects while the app is closed.
 * The phone app sets it ([CarRuntime.backgroundEngineStarter]); the engine runs the calls and
 * builds the car's model.
 */
object CarRuntime {
    @Volatile
    var backgroundEngineStarter: ((Context) -> Unit)? = null
}

/**
 * The car's state in the app's process, shared by the Flutter plugin, the Android Auto session
 * and the voice intents: the model Dart built, the people for the voice assistant, the car's
 * state, and requests that came before Dart listened.
 */
class CarDataStore {
    companion object {
        const val DEFAULT_MAX_LIST_ITEMS = 12
        const val MAX_PENDING = 32

        val shared = CarDataStore()

        /** What the car shows before Dart sent anything: the app's name while it starts. */
        fun startingModel(): WireCarModel = WireCarModel(
            tabs = emptyList(),
            rootScreenId = "notice",
            screens = listOf(
                WireCarScreen(
                    id = "notice",
                    kind = WireCarScreenKind.MESSAGE,
                    title = "NeoPBX",
                    sections = emptyList(),
                    buttons = emptyList(),
                    message = null,
                    emptyText = "",
                ),
            ),
            blocked = true,
            languageCode = "en",
            revision = 0L,
        )

        fun defaultDrivingState(): WireDrivingState = WireDrivingState(
            connected = false,
            platform = WireCarPlatform.NONE,
            driving = false,
            phoneLocked = false,
            maxListItems = DEFAULT_MAX_LIST_ITEMS.toLong(),
        )
    }

    private val lock = Any()
    private val listeners = CopyOnWriteArraySet<() -> Unit>()

    private var model: WireCarModel = startingModel()
    private var fromDart = false
    private var voiceContacts: List<WireVoiceContact> = emptyList()
    private var drivingState: WireDrivingState = defaultDrivingState()
    private val pendingCalls = ArrayDeque<WireCallRequest>()
    private val pendingActions = ArrayDeque<WireCarActionRequest>()
    private var dispatcher: CarActionDispatcher? = null

    fun currentModel(): WireCarModel = synchronized(lock) { model }

    fun hasModelFromDart(): Boolean = synchronized(lock) { fromDart }

    /**
     * Voice calls are refused while signed out or locked. Before Dart sent its first model they
     * wait for it, and Dart checks again.
     */
    fun isCallAllowed(): Boolean = synchronized(lock) { !fromDart || !model.blocked }

    fun currentVoiceContacts(): List<WireVoiceContact> = synchronized(lock) { voiceContacts }

    fun currentDrivingState(): WireDrivingState = synchronized(lock) { drivingState }

    fun screen(id: String): WireCarScreen? = synchronized(lock) { model.screens.firstOrNull { it.id == id } }

    fun updateModel(next: WireCarModel) {
        synchronized(lock) {
            model = next
            fromDart = true
        }
        notifyListeners()
    }

    fun updateVoiceContacts(contacts: List<WireVoiceContact>) {
        synchronized(lock) { voiceContacts = contacts.toList() }
    }

    fun updateDrivingState(next: WireDrivingState) {
        val target: CarActionDispatcher?
        synchronized(lock) {
            if (drivingState == next) return
            drivingState = next
            target = dispatcher
        }
        target?.dispatchDrivingState(next)
    }

    fun setDispatcher(next: CarActionDispatcher?) {
        synchronized(lock) { dispatcher = next }
    }

    fun clearDispatcher(expected: CarActionDispatcher) {
        synchronized(lock) { if (dispatcher === expected) dispatcher = null }
    }

    /** A tap on the car's screen; held until Dart listens. */
    fun dispatchAction(actionId: String, origin: WireCarOrigin = WireCarOrigin.ANDROID_AUTO) {
        val request = WireCarActionRequest(actionId = actionId, origin = origin)
        val target: CarActionDispatcher?
        synchronized(lock) {
            target = dispatcher
            if (target == null) {
                if (pendingActions.size >= MAX_PENDING) pendingActions.removeFirst()
                pendingActions.addLast(request)
            }
        }
        target?.dispatchAction(request)
    }

    fun enqueueOrDispatchCall(request: WireCallRequest) {
        val target: CarActionDispatcher?
        synchronized(lock) {
            target = dispatcher
            if (target == null) {
                if (pendingCalls.size >= MAX_PENDING) pendingCalls.removeFirst()
                pendingCalls.addLast(request)
            }
        }
        target?.dispatchCallRequest(request)
    }

    fun takePendingCallRequests(): List<WireCallRequest> = synchronized(lock) {
        val items = pendingCalls.toList()
        pendingCalls.clear()
        items
    }

    fun takePendingActions(): List<WireCarActionRequest> = synchronized(lock) {
        val items = pendingActions.toList()
        pendingActions.clear()
        items
    }

    fun addListener(listener: () -> Unit) {
        listeners.add(listener)
    }

    fun removeListener(listener: () -> Unit) {
        listeners.remove(listener)
    }

    fun resetForTesting() {
        synchronized(lock) {
            model = startingModel()
            fromDart = false
            voiceContacts = emptyList()
            drivingState = defaultDrivingState()
            pendingCalls.clear()
            pendingActions.clear()
            dispatcher = null
        }
        listeners.clear()
    }

    private fun notifyListeners() {
        for (listener in listeners) listener.invoke()
    }
}
