package org.neopbx.neopbx_car

import java.util.concurrent.CopyOnWriteArraySet

/**
 * Callback interface registered by [NeopbxCarPlugin] while a Flutter engine
 * is attached so car and voice requests reach Dart immediately.
 */
interface CarActionDispatcher {
    fun dispatchCallRequest(request: WireCallRequest)
    fun dispatchVoicemailRequest(request: WireVoicemailRequest)
    fun dispatchDrivingState(state: WireDrivingState)
}

/**
 * Thread-safe in-process state shared between the Flutter plugin, the
 * Android Auto [NeoPbxCarAppService], and voice-intent receivers.
 */
class CarDataStore {
    companion object {
        const val DEFAULT_MAX_LIST_ITEMS = 12
        const val MAX_PENDING_QUEUE = 32

        val shared = CarDataStore()

        fun defaultEnglishStrings(): WireCarStrings = WireCarStrings(
            favouritesTab = "Favourites",
            recentCallsTab = "Recent calls",
            voicemailTab = "Voicemail",
            emptyFavourites = "No favourites",
            emptyRecentCalls = "No recent calls",
            emptyVoicemail = "No voicemail",
            signInRequiredTitle = "Sign in on your phone",
            signInRequiredBody = "Open NeoPBX on your phone to sign in.",
            lockedTitle = "NeoPBX is locked",
            lockedBody = "Open NeoPBX on your phone when parked to unlock.",
            missedLabel = "Missed",
            incomingLabel = "Incoming",
            outgoingLabel = "Outgoing",
            callAction = "Call",
            playVoicemailAction = "Play",
            newVoicemailLabel = "New",
            numbersSection = "Numbers",
            voiceCallPrompt = "Call with NeoPBX",
        )

        fun defaultSnapshot(): WireCarSnapshot = WireCarSnapshot(
            favourites = emptyList(),
            recentCalls = emptyList(),
            voicemails = emptyList(),
            languageCode = "en",
            signedIn = false,
            locked = false,
            strings = defaultEnglishStrings(),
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

    private var snapshot: WireCarSnapshot = defaultSnapshot()
    private var hasSnapshotFromDart: Boolean = false
    private var donatedContacts: List<WireFavourite> = emptyList()
    private var drivingState: WireDrivingState = defaultDrivingState()
    private val pendingCallRequests = ArrayDeque<WireCallRequest>()
    private val pendingVoicemailRequests = ArrayDeque<WireVoicemailRequest>()
    private var dispatcher: CarActionDispatcher? = null

    fun currentSnapshot(): WireCarSnapshot = synchronized(lock) { snapshot }

    fun hasReceivedSnapshot(): Boolean = synchronized(lock) { hasSnapshotFromDart }

    fun isCallAllowedBySnapshot(): Boolean = synchronized(lock) {
        if (!hasSnapshotFromDart) {
            true
        } else {
            snapshot.signedIn && !snapshot.locked
        }
    }

    fun currentStrings(): WireCarStrings = synchronized(lock) { snapshot.strings }

    fun currentDonatedContacts(): List<WireFavourite> = synchronized(lock) { donatedContacts }

    fun currentDrivingState(): WireDrivingState = synchronized(lock) { drivingState }

    fun updateSnapshot(next: WireCarSnapshot) {
        synchronized(lock) {
            snapshot = next
            hasSnapshotFromDart = true
        }
        notifyListeners()
    }

    fun updateStrings(strings: WireCarStrings) {
        synchronized(lock) {
            snapshot = snapshot.copy(strings = strings)
        }
        notifyListeners()
    }

    fun updateDonatedContacts(contacts: List<WireFavourite>) {
        synchronized(lock) {
            donatedContacts = contacts.toList()
        }
    }

    fun updateDrivingState(next: WireDrivingState) {
        val activeDispatcher: CarActionDispatcher?
        synchronized(lock) {
            if (drivingState == next) {
                return
            }
            drivingState = next
            activeDispatcher = dispatcher
        }
        activeDispatcher?.dispatchDrivingState(next)
    }

    fun setDispatcher(next: CarActionDispatcher?) {
        synchronized(lock) {
            dispatcher = next
        }
    }

    fun clearDispatcher(expected: CarActionDispatcher) {
        synchronized(lock) {
            if (dispatcher === expected) {
                dispatcher = null
            }
        }
    }

    fun enqueueOrDispatchCall(request: WireCallRequest) {
        val activeDispatcher: CarActionDispatcher?
        synchronized(lock) {
            activeDispatcher = dispatcher
            if (activeDispatcher == null) {
                if (pendingCallRequests.size >= MAX_PENDING_QUEUE) {
                    pendingCallRequests.removeFirst()
                }
                pendingCallRequests.addLast(request)
            }
        }
        activeDispatcher?.dispatchCallRequest(request)
    }

    fun enqueueOrDispatchVoicemail(request: WireVoicemailRequest) {
        val activeDispatcher: CarActionDispatcher?
        synchronized(lock) {
            activeDispatcher = dispatcher
            if (activeDispatcher == null) {
                if (pendingVoicemailRequests.size >= MAX_PENDING_QUEUE) {
                    pendingVoicemailRequests.removeFirst()
                }
                pendingVoicemailRequests.addLast(request)
            }
        }
        activeDispatcher?.dispatchVoicemailRequest(request)
    }

    fun takePendingCallRequests(): List<WireCallRequest> = synchronized(lock) {
        val items = pendingCallRequests.toList()
        pendingCallRequests.clear()
        items
    }

    fun takePendingVoicemailRequests(): List<WireVoicemailRequest> = synchronized(lock) {
        val items = pendingVoicemailRequests.toList()
        pendingVoicemailRequests.clear()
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
            snapshot = defaultSnapshot()
            hasSnapshotFromDart = false
            donatedContacts = emptyList()
            drivingState = defaultDrivingState()
            pendingCallRequests.clear()
            pendingVoicemailRequests.clear()
            dispatcher = null
        }
        listeners.clear()
    }

    private fun notifyListeners() {
        for (listener in listeners) {
            listener.invoke()
        }
    }
}
