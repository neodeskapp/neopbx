import Foundation

/// Sends what the driver asks for to Dart while a Flutter engine is attached.
public protocol CarActionDispatcher: AnyObject {
    func dispatchCallRequest(_ request: CarCallRequestItem)
    func dispatchAction(_ request: CarActionRequestItem)
    func dispatchDrivingState(_ state: CarDrivingStateItem)
}

/// What the CarPlay build adds: Siri's vocabulary and interactions.
public protocol CarHostIntegration: AnyObject {
    func donateContacts(_ contacts: [CarFavouriteItem])
}

/// The car's state in the app's process, shared by the Flutter plugin, the CarPlay scene and
/// Siri: the model Dart built, the people for Siri, the car's state, and requests that came
/// before Dart listened.
public final class CarDataStore: @unchecked Sendable {
    public static let defaultMaxListItems = 12
    public static let maxPendingQueue = 32
    public static let shared = CarDataStore()

    public static func defaultDrivingState() -> CarDrivingStateItem {
        CarDrivingStateItem(
            connected: false,
            platform: .none,
            driving: false,
            phoneLocked: false,
            maxListItems: defaultMaxListItems
        )
    }

    private let lock = NSLock()
    private var model: CarModelItem = .starting
    private var fromDart = false
    private var voiceContacts: [CarFavouriteItem] = []
    private var drivingState: CarDrivingStateItem = CarDataStore.defaultDrivingState()
    private var pendingCalls: [CarCallRequestItem] = []
    private var pendingActions: [CarActionRequestItem] = []
    private weak var dispatcher: CarActionDispatcher?
    private var hostIntegration: CarHostIntegration?
    private var listeners: [UUID: () -> Void] = [:]

    public init() {}

    public func currentModel() -> CarModelItem {
        lock.lock()
        defer { lock.unlock() }
        return model
    }

    public func hasModelFromDart() -> Bool {
        lock.lock()
        defer { lock.unlock() }
        return fromDart
    }

    /// Voice calls are refused while signed out or locked. Before Dart sent its first model
    /// they wait for it, and Dart checks again.
    public func isCallAllowed() -> Bool {
        lock.lock()
        defer { lock.unlock() }
        return !fromDart || !model.blocked
    }

    public func screen(_ id: String) -> CarScreenItem? {
        lock.lock()
        defer { lock.unlock() }
        return model.screen(id)
    }

    public func currentVoiceContacts() -> [CarFavouriteItem] {
        lock.lock()
        defer { lock.unlock() }
        return voiceContacts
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

    public func updateModel(_ next: CarModelItem) {
        let callbacks: [() -> Void]
        lock.lock()
        model = next
        fromDart = true
        callbacks = Array(listeners.values)
        lock.unlock()
        callbacks.forEach { $0() }
    }

    public func updateVoiceContacts(_ contacts: [CarFavouriteItem]) {
        lock.lock()
        voiceContacts = contacts
        lock.unlock()
    }

    public func updateDrivingState(_ next: CarDrivingStateItem) {
        let target: CarActionDispatcher?
        lock.lock()
        if drivingState == next {
            lock.unlock()
            return
        }
        drivingState = next
        target = dispatcher
        lock.unlock()
        target?.dispatchDrivingState(next)
    }

    public func updatePhoneLocked(_ locked: Bool) {
        let current = currentDrivingState()
        updateDrivingState(
            CarDrivingStateItem(
                connected: current.connected,
                platform: current.platform,
                driving: current.driving,
                phoneLocked: locked,
                maxListItems: current.maxListItems
            )
        )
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

    /// A tap on the car's screen; held until Dart listens.
    public func dispatchAction(_ actionId: String, origin: CarOriginKind = .carPlay) {
        let request = CarActionRequestItem(actionId: actionId, origin: origin)
        let target: CarActionDispatcher?
        lock.lock()
        target = dispatcher
        if target == nil {
            if pendingActions.count >= Self.maxPendingQueue {
                pendingActions.removeFirst()
            }
            pendingActions.append(request)
        }
        lock.unlock()
        target?.dispatchAction(request)
    }

    public func enqueueOrDispatchCall(_ request: CarCallRequestItem) {
        let target: CarActionDispatcher?
        lock.lock()
        target = dispatcher
        if target == nil {
            if pendingCalls.count >= Self.maxPendingQueue {
                pendingCalls.removeFirst()
            }
            pendingCalls.append(request)
        }
        lock.unlock()
        target?.dispatchCallRequest(request)
    }

    public func takePendingCallRequests() -> [CarCallRequestItem] {
        lock.lock()
        defer { lock.unlock() }
        let items = pendingCalls
        pendingCalls.removeAll()
        return items
    }

    public func takePendingActions() -> [CarActionRequestItem] {
        lock.lock()
        defer { lock.unlock() }
        let items = pendingActions
        pendingActions.removeAll()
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
        model = .starting
        fromDart = false
        voiceContacts = []
        drivingState = Self.defaultDrivingState()
        pendingCalls = []
        pendingActions = []
        dispatcher = nil
        hostIntegration = nil
        listeners.removeAll()
        lock.unlock()
    }
}
