#if NEOPBX_CAR_SWIFTPM_SPLIT || NEOPBX_CARPLAY_ENABLED || NEOPBX_CARPLAY_POD
import CarPlay
import UIKit

#if NEOPBX_CAR_SWIFTPM_SPLIT || NEOPBX_CARPLAY_ENABLED
import neopbx_car
#endif

/// Scene delegate referenced by `Info-CarPlay.plist` when
/// `NEOPBX_ENABLE_CARPLAY = 1`.
@objc(NeoPbxCarPlaySceneDelegate)
public final class NeoPbxCarPlaySceneDelegate: UIResponder, CPTemplateApplicationSceneDelegate, CPSessionConfigurationDelegate {
    private let coordinator = CarPlaySceneCoordinator(
        configuration: CarPlayConfiguration.fromBundle(.main),
        store: CarDataStore.shared
    )
    private var sessionConfiguration: CPSessionConfiguration?

    public func templateApplicationScene(
        _ templateApplicationScene: CPTemplateApplicationScene,
        didConnect interfaceController: CPInterfaceController
    ) {
        let sessionConfig = CPSessionConfiguration(delegate: self)
        sessionConfiguration = sessionConfig
        coordinator.connect(
            interfaceController: LiveCarPlayInterfaceController(interfaceController),
            initialDrivingRestricted: !sessionConfig.limitedUserInterfaces.isEmpty
        )
    }

    public func templateApplicationScene(
        _ templateApplicationScene: CPTemplateApplicationScene,
        didDisconnectInterfaceController interfaceController: CPInterfaceController
    ) {
        sessionConfiguration = nil
        coordinator.disconnect()
    }

    public func sessionConfiguration(
        _ sessionConfiguration: CPSessionConfiguration,
        limitedUserInterfacesChanged limitedUserInterfaces: CPLimitableUserInterface
    ) {
        coordinator.updateDrivingRestriction(!limitedUserInterfaces.isEmpty)
    }
}
#endif
