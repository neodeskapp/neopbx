import UIKit

#if canImport(CarPlay)
import CarPlay

/// Scene delegate referenced by `Info-CarPlay.plist` when
/// `NEOPBX_ENABLE_CARPLAY = 1`.
///
/// Even if instantiated when the build setting is off, the coordinator checks
/// `CarPlayConfiguration.fromBundle(.main)` and installs no template.
@objc(NeoPbxCarPlaySceneDelegate)
public final class NeoPbxCarPlaySceneDelegate: UIResponder, CPTemplateApplicationSceneDelegate {
    private let coordinator = CarPlaySceneCoordinator(
        configuration: CarPlayConfiguration.fromBundle(.main),
        store: CarDataStore.shared
    )

    public func templateApplicationScene(
        _ templateApplicationScene: CPTemplateApplicationScene,
        didConnect interfaceController: CPInterfaceController
    ) {
        coordinator.connect(
            interfaceController: LiveCarPlayInterfaceController(interfaceController)
        )
    }

    public func templateApplicationScene(
        _ templateApplicationScene: CPTemplateApplicationScene,
        didDisconnectInterfaceController interfaceController: CPInterfaceController
    ) {
        coordinator.disconnect()
    }
}
#endif
