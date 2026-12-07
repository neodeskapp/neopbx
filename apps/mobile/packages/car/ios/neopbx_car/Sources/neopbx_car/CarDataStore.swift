import Foundation

protocol CarActionDispatcher: AnyObject {
    func dispatchCallRequest(_ request: WireCallRequest)
    func dispatchVoicemailRequest(_ request: WireVoicemailRequest)
    func dispatchDrivingState(_ state: WireDrivingState)
}

/// Thread-safe in-process state shared between the Flutter plugin, the CarPlay
/// scene delegate and Siri call intent handlers.
final class CarDataStore: @unchecked Sendable {
    static let defaultMaxListItems = 12
    static let maxPendingQueue = 32
    static let shared = CarDataStore()

    static func defaultEnglishStrings() -> WireCarStrings {
        return WireCarStrings(
            favouritesTab: "Favourites",
            recentCallsTab: "Recent calls",
            voicemailTab: "Voicemail",
            emptyFavourites: "No favourites",
            emptyRecentCalls: "No recent calls",
            emptyVoicemail: "No voicemail",
            signInRequiredTitle: "Sign in on your phone",
            signInRequiredBody: "Open NeoPBX on your phone to sign in.",
            missedLabel: "Missed",
            incomingLabel: "Incoming",
            outgoingLabel: "Outgoing",
            callAction: "Call",
            playVoicemailAction: "Play",
            newVoicemailLabel: "New",
            numbersSection: "Numbers",
            voiceCallPrompt: "Call with NeoPBX"
        )
    }

    static func defaultSnapshot() -> WireCarSnapshot {
        return WireCarSnapshot(
            favourites: [],
            recentCalls: [],
            voicemails: [],
            languageCode: "en",
            signedIn: false,
            strings: defaultEnglishStrings()
        )
    }

    static func defaultDrivingState() -> WireDrivingState {
        return WireDrivingState(
            connected: false,
            platform: .none,
            driving: false,
            maxListItems: Int64(defaultMaxListItems)
        )
    }

    private let lock = NSLock()
    private var snapshot: WireCarSnapshot = CarDataStore.defaultSnapshot()
    private var donatedContacts: [WireFavourite] = []
    private var drivingState: WireDrivingState = CarDataStore.defaultDrivingState()
    private var pendingCallRequests: [WireCallRequest] = []
    private var pendingVoicemailRequests: [WireVoicemailRequest] = []
    private weak var dispatcher: CarActionDispatcher?
    private var listeners: [UUID: () -> Void] = [:]

    func currentSnapshot() -> WireCarSnapshot {
        lock.lock()
        defer { lock.unlock() }
        return snapshot
    }

    func currentStrings() -> WireCarStrings {
        lock.lock()
        defer { lock.unlock() }
        return snapshot.strings
    }

    func currentDonatedContacts() -> [WireFavourite] {
        lock.lock()
        defer { lock.unlock() }
        return donatedContacts
    }

    func currentDrivingState() -> WireDrivingState {
        lock.lock()
        defer { lock.unlock() }
        return drivingState
    }

    func updateSnapshot(_ next: WireCarSnapshot) {
        let callbacks: [() -> Void]
        lock.lock()
        snapshot = next
        callbacks = Array(listeners.values)
        lock.unlock()
        callbacks.forEach { $0() }
    }

    func updateStrings(_ strings: WireCarStrings) {
        let callbacks: [() -> Void]
        lock.lock()
        snapshot = WireCarSnapshot(
            favourites: snapshot.favourites,
            recentCalls: snapshot.recentCalls,
            voicemails: snapshot.voicemails,
            languageCode: snapshot.languageCode,
            signedIn: snapshot.signedIn,
            strings: strings
        )
        callbacks = Array(listeners.values)
        lock.unlock()
        callbacks.forEach { $0() }
    }

    func updateDonatedContacts(_ contacts: [WireFavourite]) {
        lock.lock()
        donatedContacts = contacts
        lock.unlock()
    }

    func updateDrivingState(_ next: WireDrivingState) {
        let activeDispatcher: CarActionDispatcher?
        lock.lock()
        if drivingState == next {
            lock.unlock()
            return
        }
        drivingState = next
        activeDispatcher = dispatcher
        lock.unlock()
        activeDispatcher?.dispatchDrivingState(next)
    }

    func setDispatcher(_ next: CarActionDispatcher?) {
        lock.lock()
        dispatcher = next
        lock.unlock()
    }

    func enqueueOrDispatchCall(_ request: WireCallRequest) {
        let activeDispatcher: CarActionDispatcher?
        lock.lock()
        activeDispatcher = dispatcher
        if activeDispatcher == nil {
            if pendingCallRequests.count >= Self.maxPendingQueue {
                pendingCallRequests.removeFirst()
            }
            pendingCallRequests.append(request)
        }
        lock.unlock()
        activeDispatcher?.dispatchCallRequest(request)
    }

    func enqueueOrDispatchVoicemail(_ request: WireVoicemailRequest) {
        let activeDispatcher: CarActionDispatcher?
        lock.lock()
        activeDispatcher = dispatcher
        if activeDispatcher == nil {
            if pendingVoicemailRequests.count >= Self.maxPendingQueue {
                pendingVoicemailRequests.removeFirst()
            }
            pendingVoicemailRequests.append(request)
        }
        lock.unlock()
        activeDispatcher?.dispatchVoicemailRequest(request)
    }

    func takePendingCallRequests() -> [WireCallRequest] {
        lock.lock()
        defer { lock.unlock() }
        let items = pendingCallRequests
        pendingCallRequests.removeAll()
        return items
    }

    func takePendingVoicemailRequests() -> [WireVoicemailRequest] {
        lock.lock()
        defer { lock.unlock() }
        let items = pendingVoicemailRequests
        pendingVoicemailRequests.removeAll()
        return items
    }

    @discardableResult
    func addListener(_ listener: @escaping () -> Void) -> UUID {
        let token = UUID()
        lock.lock()
        listeners[token] = listener
        lock.unlock()
        return token
    }

    func removeListener(_ token: UUID) {
        lock.lock()
        listeners.removeValue(forKey: token)
        lock.unlock()
    }

    func resetForTesting() {
        lock.lock()
        snapshot = Self.defaultSnapshot()
        donatedContacts = []
        drivingState = Self.defaultDrivingState()
        pendingCallRequests = []
        pendingVoicemailRequests = []
        dispatcher = nil
        listeners.removeAll()
        lock.unlock()
    }
}
