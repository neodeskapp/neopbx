import Foundation

public enum CarCallDirectionKind: Equatable, Sendable {
    case incoming
    case outgoing
    case missed
}

public enum CarOriginKind: Equatable, Sendable {
    case carPlay
    case androidAuto
    case siri
    case googleAssistant
}

public enum CarPlatformKind: Equatable, Sendable {
    case none
    case carPlay
    case androidAuto
}

public struct CarPhoneNumberItem: Equatable, Sendable {
    public let label: String
    public let number: String

    public init(label: String, number: String) {
        self.label = label
        self.number = number
    }
}

public struct CarFavouriteItem: Equatable, Sendable {
    public let id: String
    public let name: String
    public let number: String
    public let additionalNumbers: [CarPhoneNumberItem]
    public let phoneSystemId: String
    public let phoneSystemName: String
    public let subtitle: String?

    public init(
        id: String,
        name: String,
        number: String,
        additionalNumbers: [CarPhoneNumberItem],
        phoneSystemId: String,
        phoneSystemName: String,
        subtitle: String?
    ) {
        self.id = id
        self.name = name
        self.number = number
        self.additionalNumbers = additionalNumbers
        self.phoneSystemId = phoneSystemId
        self.phoneSystemName = phoneSystemName
        self.subtitle = subtitle
    }
}

public struct CarRecentCallItem: Equatable, Sendable {
    public let id: String
    public let name: String
    public let number: String
    public let time: String
    public let duration: String?
    public let direction: CarCallDirectionKind
    public let phoneSystemId: String
    public let phoneSystemName: String
    public let contactId: String?
    public let additionalNumbers: [CarPhoneNumberItem]

    public init(
        id: String,
        name: String,
        number: String,
        time: String,
        duration: String?,
        direction: CarCallDirectionKind,
        phoneSystemId: String,
        phoneSystemName: String,
        contactId: String?,
        additionalNumbers: [CarPhoneNumberItem]
    ) {
        self.id = id
        self.name = name
        self.number = number
        self.time = time
        self.duration = duration
        self.direction = direction
        self.phoneSystemId = phoneSystemId
        self.phoneSystemName = phoneSystemName
        self.contactId = contactId
        self.additionalNumbers = additionalNumbers
    }
}

public struct CarVoicemailItem: Equatable, Sendable {
    public let id: String
    public let name: String
    public let number: String
    public let time: String
    public let duration: String
    public let phoneSystemId: String
    public let phoneSystemName: String
    public let heard: Bool

    public init(
        id: String,
        name: String,
        number: String,
        time: String,
        duration: String,
        phoneSystemId: String,
        phoneSystemName: String,
        heard: Bool
    ) {
        self.id = id
        self.name = name
        self.number = number
        self.time = time
        self.duration = duration
        self.phoneSystemId = phoneSystemId
        self.phoneSystemName = phoneSystemName
        self.heard = heard
    }
}

public struct CarStringsItem: Equatable, Sendable {
    public let favouritesTab: String
    public let recentCallsTab: String
    public let voicemailTab: String
    public let emptyFavourites: String
    public let emptyRecentCalls: String
    public let emptyVoicemail: String
    public let signInRequiredTitle: String
    public let signInRequiredBody: String
    public let lockedTitle: String
    public let lockedBody: String
    public let missedLabel: String
    public let incomingLabel: String
    public let outgoingLabel: String
    public let callAction: String
    public let playVoicemailAction: String
    public let newVoicemailLabel: String
    public let numbersSection: String
    public let voiceCallPrompt: String

    public init(
        favouritesTab: String,
        recentCallsTab: String,
        voicemailTab: String,
        emptyFavourites: String,
        emptyRecentCalls: String,
        emptyVoicemail: String,
        signInRequiredTitle: String,
        signInRequiredBody: String,
        lockedTitle: String = "NeoPBX is locked",
        lockedBody: String = "Open NeoPBX on your phone when parked to unlock.",
        missedLabel: String,
        incomingLabel: String,
        outgoingLabel: String,
        callAction: String,
        playVoicemailAction: String,
        newVoicemailLabel: String,
        numbersSection: String,
        voiceCallPrompt: String
    ) {
        self.favouritesTab = favouritesTab
        self.recentCallsTab = recentCallsTab
        self.voicemailTab = voicemailTab
        self.emptyFavourites = emptyFavourites
        self.emptyRecentCalls = emptyRecentCalls
        self.emptyVoicemail = emptyVoicemail
        self.signInRequiredTitle = signInRequiredTitle
        self.signInRequiredBody = signInRequiredBody
        self.lockedTitle = lockedTitle
        self.lockedBody = lockedBody
        self.missedLabel = missedLabel
        self.incomingLabel = incomingLabel
        self.outgoingLabel = outgoingLabel
        self.callAction = callAction
        self.playVoicemailAction = playVoicemailAction
        self.newVoicemailLabel = newVoicemailLabel
        self.numbersSection = numbersSection
        self.voiceCallPrompt = voiceCallPrompt
    }
}

public struct CarSnapshotItem: Equatable, Sendable {
    public let favourites: [CarFavouriteItem]
    public let recentCalls: [CarRecentCallItem]
    public let voicemails: [CarVoicemailItem]
    public let languageCode: String
    public let signedIn: Bool
    public let locked: Bool
    public let strings: CarStringsItem

    public init(
        favourites: [CarFavouriteItem],
        recentCalls: [CarRecentCallItem],
        voicemails: [CarVoicemailItem],
        languageCode: String,
        signedIn: Bool,
        locked: Bool = false,
        strings: CarStringsItem
    ) {
        self.favourites = favourites
        self.recentCalls = recentCalls
        self.voicemails = voicemails
        self.languageCode = languageCode
        self.signedIn = signedIn
        self.locked = locked
        self.strings = strings
    }
}

public struct CarCallRequestItem: Equatable, Sendable {
    public let number: String?
    public let personName: String?
    public let contactId: String?
    public let phoneSystemId: String?
    public let origin: CarOriginKind

    public init(
        number: String?,
        personName: String?,
        contactId: String?,
        phoneSystemId: String?,
        origin: CarOriginKind
    ) {
        self.number = number
        self.personName = personName
        self.contactId = contactId
        self.phoneSystemId = phoneSystemId
        self.origin = origin
    }
}

public struct CarVoicemailRequestItem: Equatable, Sendable {
    public let voicemailId: String
    public let phoneSystemId: String
    public let origin: CarOriginKind

    public init(
        voicemailId: String,
        phoneSystemId: String,
        origin: CarOriginKind
    ) {
        self.voicemailId = voicemailId
        self.phoneSystemId = phoneSystemId
        self.origin = origin
    }
}

public struct CarDrivingStateItem: Equatable, Sendable {
    public let connected: Bool
    public let platform: CarPlatformKind
    public let driving: Bool
    public let phoneLocked: Bool
    public let maxListItems: Int

    public init(
        connected: Bool,
        platform: CarPlatformKind,
        driving: Bool,
        phoneLocked: Bool = false,
        maxListItems: Int
    ) {
        self.connected = connected
        self.platform = platform
        self.driving = driving
        self.phoneLocked = phoneLocked
        self.maxListItems = maxListItems
    }
}

enum CarWireMapper {
    static func fromWire(_ item: WirePhoneNumber) -> CarPhoneNumberItem {
        CarPhoneNumberItem(label: item.label, number: item.number)
    }

    static func fromWire(_ item: WireFavourite) -> CarFavouriteItem {
        CarFavouriteItem(
            id: item.id,
            name: item.name,
            number: item.number,
            additionalNumbers: item.additionalNumbers.map(fromWire),
            phoneSystemId: item.phoneSystemId,
            phoneSystemName: item.phoneSystemName,
            subtitle: item.subtitle
        )
    }

    static func fromWire(_ direction: WireCallDirection) -> CarCallDirectionKind {
        switch direction {
        case .incoming: return .incoming
        case .outgoing: return .outgoing
        case .missed: return .missed
        }
    }

    static func fromWire(_ item: WireRecentCall) -> CarRecentCallItem {
        CarRecentCallItem(
            id: item.id,
            name: item.name,
            number: item.number,
            time: item.time,
            duration: item.duration,
            direction: fromWire(item.direction),
            phoneSystemId: item.phoneSystemId,
            phoneSystemName: item.phoneSystemName,
            contactId: item.contactId,
            additionalNumbers: item.additionalNumbers.map(fromWire)
        )
    }

    static func fromWire(_ item: WireVoicemail) -> CarVoicemailItem {
        CarVoicemailItem(
            id: item.id,
            name: item.name,
            number: item.number,
            time: item.time,
            duration: item.duration,
            phoneSystemId: item.phoneSystemId,
            phoneSystemName: item.phoneSystemName,
            heard: item.heard
        )
    }

    static func fromWire(_ item: WireCarStrings) -> CarStringsItem {
        CarStringsItem(
            favouritesTab: item.favouritesTab,
            recentCallsTab: item.recentCallsTab,
            voicemailTab: item.voicemailTab,
            emptyFavourites: item.emptyFavourites,
            emptyRecentCalls: item.emptyRecentCalls,
            emptyVoicemail: item.emptyVoicemail,
            signInRequiredTitle: item.signInRequiredTitle,
            signInRequiredBody: item.signInRequiredBody,
            lockedTitle: item.lockedTitle,
            lockedBody: item.lockedBody,
            missedLabel: item.missedLabel,
            incomingLabel: item.incomingLabel,
            outgoingLabel: item.outgoingLabel,
            callAction: item.callAction,
            playVoicemailAction: item.playVoicemailAction,
            newVoicemailLabel: item.newVoicemailLabel,
            numbersSection: item.numbersSection,
            voiceCallPrompt: item.voiceCallPrompt
        )
    }

    static func fromWire(_ item: WireCarSnapshot) -> CarSnapshotItem {
        CarSnapshotItem(
            favourites: item.favourites.map(fromWire),
            recentCalls: item.recentCalls.map(fromWire),
            voicemails: item.voicemails.map(fromWire),
            languageCode: item.languageCode,
            signedIn: item.signedIn,
            locked: item.locked,
            strings: fromWire(item.strings)
        )
    }

    static func toWire(_ origin: CarOriginKind) -> WireCarOrigin {
        switch origin {
        case .carPlay: return .carPlay
        case .androidAuto: return .androidAuto
        case .siri: return .siri
        case .googleAssistant: return .googleAssistant
        }
    }

    static func toWire(_ platform: CarPlatformKind) -> WireCarPlatform {
        switch platform {
        case .none: return .none
        case .carPlay: return .carPlay
        case .androidAuto: return .androidAuto
        }
    }

    static func toWire(_ item: CarCallRequestItem) -> WireCallRequest {
        WireCallRequest(
            number: item.number,
            personName: item.personName,
            contactId: item.contactId,
            phoneSystemId: item.phoneSystemId,
            origin: toWire(item.origin)
        )
    }

    static func toWire(_ item: CarVoicemailRequestItem) -> WireVoicemailRequest {
        WireVoicemailRequest(
            voicemailId: item.voicemailId,
            phoneSystemId: item.phoneSystemId,
            origin: toWire(item.origin)
        )
    }

    static func toWire(_ item: CarDrivingStateItem) -> WireDrivingState {
        WireDrivingState(
            connected: item.connected,
            platform: toWire(item.platform),
            driving: item.driving,
            phoneLocked: item.phoneLocked,
            maxListItems: Int64(item.maxListItems)
        )
    }
}
