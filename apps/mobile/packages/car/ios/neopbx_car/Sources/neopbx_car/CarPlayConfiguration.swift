import Foundation

/// Build-time and Info.plist configuration gating the CarPlay scene.
///
/// The default build keeps `NEOPBX_ENABLE_CARPLAY = 0`, which omits both the
/// `CPTemplateApplicationSceneSessionRoleApplication` scene entry and the
/// `NeoPbxCarPlayEnabled` flag from `Info.plist`, and attaches no CarPlay
/// entitlements file.
public struct CarPlayConfiguration: Equatable, Sendable {
    public static let infoPlistFlagKey = "NeoPbxCarPlayEnabled"
    public static let sceneRoleKey = "CPTemplateApplicationSceneSessionRoleApplication"

    public let isCarPlayEnabled: Bool
    public let hasDeclaredCarPlayScene: Bool

    public init(isCarPlayEnabled: Bool, hasDeclaredCarPlayScene: Bool? = nil) {
        self.isCarPlayEnabled = isCarPlayEnabled
        self.hasDeclaredCarPlayScene = hasDeclaredCarPlayScene ?? isCarPlayEnabled
    }

    public static let disabled = CarPlayConfiguration(
        isCarPlayEnabled: false,
        hasDeclaredCarPlayScene: false
    )

    public static let enabled = CarPlayConfiguration(
        isCarPlayEnabled: true,
        hasDeclaredCarPlayScene: true
    )

    /// Evaluates whether the running app bundle has CarPlay turned on.
    ///
    /// Both the explicit `NeoPbxCarPlayEnabled` flag and a CarPlay template
    /// scene declaration under `UIApplicationSceneManifest` must be present.
    public static func fromBundle(_ bundle: Bundle = .main) -> CarPlayConfiguration {
        return fromInfoDictionary(bundle.infoDictionary ?? [:])
    }

    public static func fromInfoDictionary(_ info: [String: Any]) -> CarPlayConfiguration {
        let flagEnabled = (info[infoPlistFlagKey] as? Bool) == true
        let hasScene = declaresCarPlayScene(in: info)
        return CarPlayConfiguration(
            isCarPlayEnabled: flagEnabled && hasScene,
            hasDeclaredCarPlayScene: hasScene
        )
    }

    public static func declaresCarPlayScene(in info: [String: Any]) -> Bool {
        guard
            let manifest = info["UIApplicationSceneManifest"] as? [String: Any],
            let configs = manifest["UISceneConfigurations"] as? [String: Any],
            let carPlayScenes = configs[sceneRoleKey] as? [[String: Any]]
        else {
            return false
        }
        return !carPlayScenes.isEmpty
    }
}
