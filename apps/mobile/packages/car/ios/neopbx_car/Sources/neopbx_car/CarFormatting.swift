import Foundation

/// Pure formatting and driver-distraction clamping helpers for CarPlay.
public enum CarFormatting {
    public static let minListItems = 1
    public static let hardMaxListItems = 12
    public static let maxContactNumbers = 4
    public static let maxTemplateDepth = 5
    public static let defaultTabCount = 3

    public static func clampListLimit(_ hostLimit: Int) -> Int {
        if hostLimit <= 0 {
            return hardMaxListItems
        }
        return max(minListItems, min(hostLimit, hardMaxListItems))
    }

    public static func clampTabCount(_ hostTabLimit: Int) -> Int {
        if hostTabLimit <= 0 {
            return defaultTabCount
        }
        return max(1, min(hostTabLimit, defaultTabCount))
    }

    public static func hasMultiplePhoneSystems(_ snapshot: CarSnapshotItem) -> Bool {
        var ids = Set<String>()
        for item in snapshot.favourites where !item.phoneSystemId.isEmpty {
            ids.insert(item.phoneSystemId)
        }
        for item in snapshot.recentCalls where !item.phoneSystemId.isEmpty {
            ids.insert(item.phoneSystemId)
        }
        for item in snapshot.voicemails where !item.phoneSystemId.isEmpty {
            ids.insert(item.phoneSystemId)
        }
        return ids.count > 1
    }

    public static func joinAttributes(_ parts: [String?]) -> String {
        return parts
            .compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .joined(separator: ", ")
    }

    public static func favouriteSubtitle(
        _ favourite: CarFavouriteItem,
        showPhoneSystem: Bool
    ) -> String {
        return joinAttributes([
            favourite.number,
            favourite.subtitle,
            showPhoneSystem ? favourite.phoneSystemName : nil,
        ])
    }

    public static func directionLabel(
        _ direction: CarCallDirectionKind,
        strings: CarStringsItem
    ) -> String {
        switch direction {
        case .incoming:
            return strings.incomingLabel
        case .outgoing:
            return strings.outgoingLabel
        case .missed:
            return strings.missedLabel
        }
    }

    public static func recentCallSubtitle(
        _ call: CarRecentCallItem,
        strings: CarStringsItem,
        showPhoneSystem: Bool
    ) -> String {
        return joinAttributes([
            directionLabel(call.direction, strings: strings),
            call.number,
            call.time,
            showPhoneSystem ? call.phoneSystemName : nil,
        ])
    }

    public static func voicemailSubtitle(
        _ voicemail: CarVoicemailItem,
        strings: CarStringsItem,
        showPhoneSystem: Bool
    ) -> String {
        return joinAttributes([
            voicemail.heard ? nil : strings.newVoicemailLabel,
            voicemail.time,
            voicemail.duration,
            showPhoneSystem ? voicemail.phoneSystemName : nil,
        ])
    }

    public static func allNumbers(
        for favourite: CarFavouriteItem,
        strings: CarStringsItem
    ) -> [CarPhoneNumberItem] {
        var result: [CarPhoneNumberItem] = [
            CarPhoneNumberItem(label: strings.callAction, number: favourite.number)
        ]
        for extra in favourite.additionalNumbers {
            if result.count >= maxContactNumbers {
                break
            }
            if !extra.number.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                result.append(extra)
            }
        }
        return result
    }
}
