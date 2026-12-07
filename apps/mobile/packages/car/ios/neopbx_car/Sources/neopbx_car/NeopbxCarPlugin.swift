import Flutter
import UIKit

#if canImport(Intents)
import Intents
#endif

/// Flutter plugin entry point bridging Pigeon [CarHostApi] / [CarFlutterApi]
/// with CarPlay and Siri call intents.
public final class NeopbxCarPlugin: NSObject, FlutterPlugin, CarHostApi {
    private let store: CarDataStore
    private let configurationProvider: () -> CarPlayConfiguration
    private var flutterApi: CarFlutterApi?

    #if canImport(Intents)
    private let siriHandler: NeoPbxStartCallIntentHandler
    #endif

    private static var sharedInstance: NeopbxCarPlugin?

    public override convenience init() {
        self.init(
            store: .shared,
            configurationProvider: { CarPlayConfiguration.fromBundle(.main) }
        )
    }

    init(
        store: CarDataStore,
        configurationProvider: @escaping () -> CarPlayConfiguration
    ) {
        self.store = store
        self.configurationProvider = configurationProvider
        #if canImport(Intents)
        self.siriHandler = NeoPbxStartCallIntentHandler(store: store)
        #endif
        super.init()
    }

    public static func register(with registrar: FlutterPluginRegistrar) {
        let instance = NeopbxCarPlugin()
        sharedInstance = instance
        let api = CarFlutterApi(binaryMessenger: registrar.messenger())
        instance.flutterApi = api
        CarHostApiSetup.setUp(binaryMessenger: registrar.messenger(), api: instance)
        instance.store.setDispatcher(instance)
    }

    #if canImport(Intents)
    /// Forward `UIApplicationDelegate.application(_:handlerFor:)` here so Siri
    /// `INStartCallIntent` requests route through the shared Dart call stream.
    public static func handler(for intent: INIntent) -> Any? {
        guard intent is INStartCallIntent else {
            return nil
        }
        return sharedInstance?.siriHandler ?? NeoPbxStartCallIntentHandler(store: .shared)
    }

    /// Forward `UIApplicationDelegate.application(_:continue:restorationHandler:)`
    /// or `UISceneDelegate.scene(_:continue:)` here for Siri handoff activities.
    public static func handleUserActivity(_ userActivity: NSUserActivity) -> Bool {
        let handler = sharedInstance?.siriHandler ?? NeoPbxStartCallIntentHandler(store: .shared)
        return handler.handleUserActivity(userActivity)
    }
    #endif

    // MARK: - CarHostApi

    func updateSnapshot(snapshot: WireCarSnapshot) throws {
        store.updateSnapshot(snapshot)
    }

    func updateStrings(strings: WireCarStrings) throws {
        store.updateStrings(strings)
    }

    func donateContacts(contacts: [WireFavourite]) throws {
        store.updateDonatedContacts(contacts)
        #if canImport(Intents)
        siriHandler.donateContacts(contacts)
        #endif
    }

    func getCapabilities() throws -> WireCarCapabilities {
        let config = configurationProvider()
        let maxItems = CarFormatting.clampListLimit(Int(store.currentDrivingState().maxListItems))
        return WireCarCapabilities(
            platform: .carPlay,
            carUiEnabled: config.isCarPlayEnabled,
            keypadAllowed: false,
            voiceCallingSupported: true,
            maxListItems: Int64(maxItems),
            maxTabs: Int64(CarFormatting.defaultTabCount)
        )
    }

    func getDrivingState() throws -> WireDrivingState {
        return store.currentDrivingState()
    }

    func takePendingCallRequests() throws -> [WireCallRequest] {
        return store.takePendingCallRequests()
    }

    func takePendingVoicemailRequests() throws -> [WireVoicemailRequest] {
        return store.takePendingVoicemailRequests()
    }
}

extension NeopbxCarPlugin: CarActionDispatcher {
    func dispatchCallRequest(_ request: WireCallRequest) {
        guard let api = flutterApi else { return }
        Task { @MainActor in
            try? await api.onCallRequested(request: request)
        }
    }

    func dispatchVoicemailRequest(_ request: WireVoicemailRequest) {
        guard let api = flutterApi else { return }
        Task { @MainActor in
            try? await api.onVoicemailRequested(request: request)
        }
    }

    func dispatchDrivingState(_ state: WireDrivingState) {
        guard let api = flutterApi else { return }
        Task { @MainActor in
            try? await api.onDrivingStateChanged(state: state)
        }
    }
}
