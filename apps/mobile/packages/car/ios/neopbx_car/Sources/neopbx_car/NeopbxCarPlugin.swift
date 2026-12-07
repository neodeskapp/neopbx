import Flutter
import Foundation
import UIKit

/// Flutter plugin entry point bridging Pigeon `CarHostApi` and `CarFlutterApi`
/// with `CarDataStore`.
///
/// The core plugin links neither `CarPlay` nor `Intents` so normal builds
/// (`NEOPBX_ENABLE_CARPLAY = 0`) contain no CarPlay or Siri framework symbols.
/// When `NEOPBX_ENABLE_CARPLAY = 1`, the app delegate installs
/// `NeoPbxCarPlayIntegration` from `neopbx_car_carplay`.
public final class NeopbxCarPlugin: NSObject, FlutterPlugin, CarHostApi {
    private let store: CarDataStore
    private let configurationProvider: () -> CarPlayConfiguration
    private var flutterApi: CarFlutterApi?
    private var lockObservers: [NSObjectProtocol] = []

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
        super.init()
    }

    deinit {
        for observer in lockObservers {
            NotificationCenter.default.removeObserver(observer)
        }
    }

    public static func register(with registrar: FlutterPluginRegistrar) {
        let instance = NeopbxCarPlugin()
        sharedInstance = instance
        let api = CarFlutterApi(binaryMessenger: registrar.messenger())
        instance.flutterApi = api
        CarHostApiSetup.setUp(binaryMessenger: registrar.messenger(), api: instance)
        instance.store.setDispatcher(instance)
        instance.observeProtectedDataAvailability()
    }

    private func observeProtectedDataAvailability() {
        let center = NotificationCenter.default
        let syncLockState = { [weak self] in
            guard let self else { return }
            let locked = !UIApplication.shared.isProtectedDataAvailable
            self.store.updatePhoneLocked(locked)
        }
        DispatchQueue.main.async {
            syncLockState()
        }
        let lockToken = center.addObserver(
            forName: UIApplication.protectedDataWillBecomeUnavailableNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.store.updatePhoneLocked(true)
        }
        let unlockToken = center.addObserver(
            forName: UIApplication.protectedDataDidBecomeAvailableNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.store.updatePhoneLocked(false)
        }
        lockObservers = [lockToken, unlockToken]
    }

    // MARK: - CarHostApi

    func updateSnapshot(snapshot: WireCarSnapshot) throws {
        store.updateSnapshot(CarWireMapper.fromWire(snapshot))
    }

    func updateStrings(strings: WireCarStrings) throws {
        store.updateStrings(CarWireMapper.fromWire(strings))
    }

    func donateContacts(contacts: [WireFavourite]) throws {
        let mapped = contacts.map(CarWireMapper.fromWire)
        store.updateDonatedContacts(mapped)
        let config = configurationProvider()
        if config.isSiriEnabled {
            store.currentHostIntegration()?.donateContacts(mapped)
        }
    }

    func getCapabilities() throws -> WireCarCapabilities {
        let config = configurationProvider()
        let maxItems = CarFormatting.clampListLimit(store.currentDrivingState().maxListItems)
        return WireCarCapabilities(
            platform: .carPlay,
            carUiEnabled: config.isCarPlayEnabled,
            keypadAllowed: false,
            voiceCallingSupported: config.isSiriEnabled,
            maxListItems: Int64(maxItems),
            maxTabs: Int64(CarFormatting.defaultTabCount)
        )
    }

    func getDrivingState() throws -> WireDrivingState {
        return CarWireMapper.toWire(store.currentDrivingState())
    }

    func takePendingCallRequests() throws -> [WireCallRequest] {
        return store.takePendingCallRequests().map(CarWireMapper.toWire)
    }

    func takePendingVoicemailRequests() throws -> [WireVoicemailRequest] {
        return store.takePendingVoicemailRequests().map(CarWireMapper.toWire)
    }
}

extension NeopbxCarPlugin: CarActionDispatcher {
    public func dispatchCallRequest(_ request: CarCallRequestItem) {
        guard let api = flutterApi else { return }
        let wire = CarWireMapper.toWire(request)
        Task { @MainActor in
            try? await api.onCallRequested(request: wire)
        }
    }

    public func dispatchVoicemailRequest(_ request: CarVoicemailRequestItem) {
        guard let api = flutterApi else { return }
        let wire = CarWireMapper.toWire(request)
        Task { @MainActor in
            try? await api.onVoicemailRequested(request: wire)
        }
    }

    public func dispatchDrivingState(_ state: CarDrivingStateItem) {
        guard let api = flutterApi else { return }
        let wire = CarWireMapper.toWire(state)
        Task { @MainActor in
            try? await api.onDrivingStateChanged(state: wire)
        }
    }
}
