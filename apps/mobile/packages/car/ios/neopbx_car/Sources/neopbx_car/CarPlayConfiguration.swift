import Foundation

/// Build-time and Info.plist configuration gating the CarPlay scene and Siri.
///
/// The default build keeps `NEOPBX_ENABLE_CARPLAY = 0`, which omits the
/// `CPTemplateApplicationSceneSessionRoleApplication` scene entry, Siri keys,
/// `NeoPbxCarPlayEnabled`, and `NeoPbxSiriEnabled` from `Info.plist`, attaches
/// no entitlements file, and links neither `CarPlay` nor `Intents`.
public struct CarPlayConfiguration: Equatable, Sendable {
    public static let infoPlistFlagKey = "NeoPbxCarPlayEnabled"
    public static let siriPlistFlagKey = "NeoPbxSiriEnabled"
    public static let sceneRoleKey = "CPTemplateApplicationSceneSessionRoleApplication"

    public let isCarPlayEnabled: Bool
    public let hasDeclaredCarPlayScene: Bool
    public let isSiriEnabled: Bool

    public init(
        isCarPlayEnabled: Bool,
        hasDeclaredCarPlayScene: Bool? = nil,
        isSiriEnabled: Bool? = nil
    ) {
        self.isCarPlayEnabled = isCarPlayEnabled
        self.hasDeclaredCarPlayScene = hasDeclaredCarPlayScene ?? isCarPlayEnabled
        self.isSiriEnabled = isSiriEnabled ?? isCarPlayEnabled
    }

    public static let disabled = CarPlayConfiguration(
        isCarPlayEnabled: false,
        hasDeclaredCarPlayScene: false,
        isSiriEnabled: false
    )

    public static let enabled = CarPlayConfiguration(
        isCarPlayEnabled: true,
        hasDeclaredCarPlayScene: true,
        isSiriEnabled: true
    )

    /// Evaluates whether the running app bundle has CarPlay and Siri turned on.
    public static func fromBundle(_ bundle: Bundle = .main) -> CarPlayConfiguration {
        return fromInfoDictionary(bundle.infoDictionary ?? [:])
    }

    public static func fromInfoDictionary(_ info: [String: Any]) -> CarPlayConfiguration {
        let flagEnabled = (info[infoPlistFlagKey] as? Bool) == true
        let hasScene = declaresCarPlayScene(in: info)
        let siriEnabled = declaresSiriSupport(in: info)
        return CarPlayConfiguration(
            isCarPlayEnabled: flagEnabled && hasScene,
            hasDeclaredCarPlayScene: hasScene,
            isSiriEnabled: siriEnabled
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

    public static func declaresSiriSupport(in info: [String: Any]) -> Bool {
        let siriFlag = (info[siriPlistFlagKey] as? Bool) == true
        let hasUsageDescription =
            (info["NSSiriUsageDescription"] as? String)?
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .isEmpty == false
        let supportedIntents = info["INIntentsSupported"] as? [String] ?? []
        return siriFlag && hasUsageDescription && supportedIntents.contains("INStartCallIntent")
    }
}
