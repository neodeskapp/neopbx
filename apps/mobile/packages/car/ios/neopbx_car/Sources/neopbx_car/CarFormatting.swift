import Foundation

/// The limits the car screens keep on CarPlay (CarPlay Developer Guide, October 2026).
public enum CarFormatting {
    public static let minListItems = 1
    /// Some cars cut every list to 12 rows.
    public static let hardMaxListItems = 12
    /// Communication apps may push up to five templates, the root included.
    public static let maxTemplateDepth = 5
    /// The model has four tabs; CarPlay allows five for communication apps.
    public static let defaultTabCount = 4

    public static func clampListLimit(_ hostLimit: Int) -> Int {
        return min(max(hostLimit, minListItems), hardMaxListItems)
    }

    public static func clampTabCount(_ hostTabLimit: Int) -> Int {
        return min(max(hostTabLimit, 1), defaultTabCount)
    }
}
