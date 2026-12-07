import Foundation

public protocol CarActionDispatcher: AnyObject {
    func dispatchCallRequest(_ request: CarCallRequestItem)
    func dispatchVoicemailRequest(_ request: CarVoicemailRequestItem)
    func dispatchDrivingState(_ state: CarDrivingStateItem)
}

public protocol CarHostIntegration: AnyObject {
    func donateContacts(_ contacts: [CarFavouriteItem])
}

/// Thread-safe in-process state shared between the Flutter plugin, the CarPlay
/// scene delegate and Siri call intent handlers.
public final class CarDataStore: @unchecked Sendable {
    public static let defaultMaxListItems = 12
    public static let maxPendingQueue = 32
    public static let shared = CarDataStore()

    public static func defaultEnglishStrings() -> CarStringsItem {
        return CarStringsItem(
            favouritesTab: "Favourites",
            recentCallsTab: "Recent calls",
            voicemailTab: "Voicemail",
            emptyFavourites: "No favourites",
            emptyRecentCalls: "No recent calls",
            emptyVoicemail: "No voicemail",
            signInRequiredTitle: "Sign in on your phone",
            signInRequiredBody: "Open NeoPBX on your phone to sign in.",
            lockedTitle: "NeoPBX is locked",
            lockedBody: "Open NeoPBX on your phone when parked to unlock.",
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

    public static func defaultSnapshot() -> CarSnapshotItem {
        return CarSnapshotItem(
            favourites: [],
            recentCalls: [],
            voicemails: [],
            languageCode: "en",
            signedIn: false,
            locked: false,
            strings: defaultEnglishStrings()
        )
    }

    public static func defaultDrivingState() -> CarDrivingStateItem {
        return CarDrivingStateItem(
            connected: false,
            platform: .none,
            driving: false,
            phoneLocked: false,
            maxListItems: defaultMaxListItems
        )
    }

    private let lock = NSLock()
    private var snapshot: CarSnapshotItem = CarDataStore.defaultSnapshot()
    private var hasSnapshotFromDart: Bool = false
    private var donatedContacts: [CarFavouriteItem] = []
    private var drivingState: CarDrivingStateItem = CarDataStore.defaultDrivingState()
    private var pendingCallRequests: [CarCallRequestItem] = []
    private var pendingVoicemailRequests: [CarVoicemailRequestItem] = []
    private weak var dispatcher: CarActionDispatcher?
    private var hostIntegration: CarHostIntegration?
    private var listeners: [UUID: () -> Void] = [:]

    public init() {}

    public func currentSnapshot() -> CarSnapshotItem {
        lock.lock()
        defer { lock.unlock() }
        return snapshot
    }

    public func hasReceivedSnapshot() -> Bool {
        lock.lock()
        defer { lock.unlock() }
        return hasSnapshotFromDart
    }

    public func isCallAllowedBySnapshot() -> Bool {
        lock.lock()
        defer { lock.unlock() }
        if !hasSnapshotFromDart {
            return true
        }
        return snapshot.signedIn && !snapshot.locked
    }

    public func currentStrings() -> CarStringsItem {
        lock.lock()
        defer { lock.unlock() }
        return snapshot.strings
    }

    public func currentDonatedContacts() -> [CarFavouriteItem] {
        lock.lock()
        defer { lock.unlock() }
        return donatedContacts
    }

    public func currentDrivingState() -> CarDrivingStateItem {
        lock.lock()
        defer { lock.unlock() }
        return drivingState
    }

    public func setHostIntegration(_ integration: CarHostIntegration?) {
        lock.lock()
        hostIntegration = integration
        lock.unlock()
    }

    public func currentHostIntegration() -> CarHostIntegration? {
        lock.lock()
        defer { lock.unlock() }
        return hostIntegration
    }

    public func updateSnapshot(_ next: CarSnapshotItem) {
        let callbacks: [() -> Void]
        lock.lock()
        snapshot = next
        hasSnapshotFromDart = true
        callbacks = Array(listeners.values)
        lock.unlock()
        callbacks.forEach { $0() }
    }

    public func updateStrings(_ strings: CarStringsItem) {
        let callbacks: [() -> Void]
        lock.lock()
        snapshot = CarSnapshotItem(
            favourites: snapshot.favourites,
            recentCalls: snapshot.recentCalls,
            voicemails: snapshot.voicemails,
            languageCode: snapshot.languageCode,
            signedIn: snapshot.signedIn,
            locked: snapshot.locked,
            strings: strings
        )
        callbacks = Array(listeners.values)
        lock.unlock()
        callbacks.forEach { $0() }
    }

    public func updateDonatedContacts(_ contacts: [CarFavouriteItem]) {
        lock.lock()
        donatedContacts = contacts
        lock.unlock()
    }

    public func updateDrivingState(_ next: CarDrivingStateItem) {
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

    public func updatePhoneLocked(_ locked: Bool) {
        let activeDispatcher: CarActionDispatcher?
        let nextState: CarDrivingStateItem
        lock.lock()
        if drivingState.phoneLocked == locked {
            lock.unlock()
            return
        }
        nextState = CarDrivingStateItem(
            connected: drivingState.connected,
            platform: drivingState.platform,
            driving: drivingState.driving,
            phoneLocked: locked,
            maxListItems: drivingState.maxListItems
        )
        drivingState = nextState
        activeDispatcher = dispatcher
        lock.unlock()
        activeDispatcher?.dispatchDrivingState(nextState)
    }

    public func setDispatcher(_ next: CarActionDispatcher?) {
        lock.lock()
        dispatcher = next
        lock.unlock()
    }

    public func clearDispatcher(_ expected: CarActionDispatcher) {
        lock.lock()
        if dispatcher === expected {
            dispatcher = nil
        }
        lock.unlock()
    }

    public func enqueueOrDispatchCall(_ request: CarCallRequestItem) {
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

    public func enqueueOrDispatchVoicemail(_ request: CarVoicemailRequestItem) {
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

    public func takePendingCallRequests() -> [CarCallRequestItem] {
        lock.lock()
        defer { lock.unlock() }
        let items = pendingCallRequests
        pendingCallRequests.removeAll()
        return items
    }

    public func takePendingVoicemailRequests() -> [CarVoicemailRequestItem] {
        lock.lock()
        defer { lock.unlock() }
        let items = pendingVoicemailRequests
        pendingVoicemailRequests.removeAll()
        return items
    }

    @discardableResult
    public func addListener(_ listener: @escaping () -> Void) -> UUID {
        let token = UUID()
        lock.lock()
        listeners[token] = listener
        lock.unlock()
        return token
    }

    public func removeListener(_ token: UUID) {
        lock.lock()
        listeners.removeValue(forKey: token)
        lock.unlock()
    }

    public func resetForTesting() {
        lock.lock()
        snapshot = Self.defaultSnapshot()
        hasSnapshotFromDart = false
        donatedContacts = []
        drivingState = Self.defaultDrivingState()
        pendingCallRequests = []
        pendingVoicemailRequests = []
        dispatcher = nil
        hostIntegration = nil
        listeners.removeAll()
        lock.unlock()
    }
}
