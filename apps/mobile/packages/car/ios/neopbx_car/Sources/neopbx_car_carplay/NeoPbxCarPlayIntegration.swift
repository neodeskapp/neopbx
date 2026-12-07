#if NEOPBX_CAR_SWIFTPM_SPLIT || NEOPBX_CARPLAY_ENABLED || NEOPBX_CARPLAY_POD
import Foundation
import Intents

#if NEOPBX_CAR_SWIFTPM_SPLIT || NEOPBX_CARPLAY_ENABLED
import neopbx_car
#endif

/// Installs the CarPlay scene delegate reference and Siri call intent bridge
/// when the host app compiles with `NEOPBX_CARPLAY_ENABLED` (`NEOPBX_ENABLE_CARPLAY = 1`).
public final class NeoPbxCarPlayIntegration: CarHostIntegration {
    private static var shared: NeoPbxCarPlayIntegration?

    private let siriHandler: NeoPbxStartCallIntentHandler

    init(store: CarDataStore = .shared) {
        self.siriHandler = NeoPbxStartCallIntentHandler(store: store)
    }

    /// Retains `NeoPbxCarPlaySceneDelegate` for UIKit scene lookup and attaches
    /// Siri vocabulary / interaction donation to `CarDataStore`.
    public static func install(store: CarDataStore = .shared) {
        _ = NeoPbxCarPlaySceneDelegate.self
        let integration = NeoPbxCarPlayIntegration(store: store)
        shared = integration
        store.setHostIntegration(integration)
    }

    public static func handler(for intent: INIntent, bundle: Bundle = .main) -> Any? {
        guard
            CarPlayConfiguration.fromBundle(bundle).isSiriEnabled,
            intent is INStartCallIntent
        else {
            return nil
        }
        return (shared ?? NeoPbxCarPlayIntegration()).siriHandler
    }

    public static func handleUserActivity(
        _ userActivity: NSUserActivity,
        bundle: Bundle = .main
    ) -> Bool {
        guard CarPlayConfiguration.fromBundle(bundle).isSiriEnabled else {
            return false
        }
        return (shared ?? NeoPbxCarPlayIntegration()).siriHandler.handleUserActivity(userActivity)
    }

    public func donateContacts(_ contacts: [CarFavouriteItem]) {
        siriHandler.donateContacts(contacts)
    }
}
#endif
