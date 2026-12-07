#if NEOPBX_CAR_SWIFTPM_SPLIT || NEOPBX_CARPLAY_ENABLED || NEOPBX_CARPLAY_POD
import Foundation
import Intents

#if NEOPBX_CAR_SWIFTPM_SPLIT || NEOPBX_CARPLAY_ENABLED
import neopbx_car
#endif

/// Abstraction over SiriKit contact vocabulary and interaction donations so
/// donations can be verified in unit tests without an Apple Developer account.
protocol SiriDonationSink {
    func setContactNames(_ names: [INSpeakableString])
    func donateCallInteraction(for favourite: CarFavouriteItem)
}

final class SystemSiriDonationSink: SiriDonationSink {
    static let siriEnabledFlagKey = CarPlayConfiguration.siriPlistFlagKey

    private let bundle: Bundle

    init(bundle: Bundle = .main) {
        self.bundle = bundle
    }

    static func canDonateVocabulary(in info: [String: Any]) -> Bool {
        let enabled = (info[siriEnabledFlagKey] as? Bool) == true
        let hasUsageDescription =
            (info["NSSiriUsageDescription"] as? String)?
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .isEmpty == false
        return enabled && hasUsageDescription
    }

    static func canDonateInteractions(in info: [String: Any]) -> Bool {
        guard canDonateVocabulary(in: info) else {
            return false
        }
        guard let types = info["NSUserActivityTypes"] as? [String] else {
            return false
        }
        return types.contains("INStartCallIntent")
    }

    private func hasRuntimeSiriEntitlement() -> Bool {
        #if targetEnvironment(simulator)
        // Unsigned iOS Simulator builds lack a provisioning profile for
        // com.apple.developer.siri; calling INVocabulary aborts without it.
        return bundle.path(forResource: "embedded", ofType: "mobileprovision") != nil
        #else
        return true
        #endif
    }

    func setContactNames(_ names: [INSpeakableString]) {
        guard
            Self.canDonateVocabulary(in: bundle.infoDictionary ?? [:]),
            hasRuntimeSiriEntitlement()
        else {
            return
        }
        let ordered = NSOrderedSet(array: names)
        INVocabulary.shared().setVocabulary(ordered, of: .contactName)
    }

    func donateCallInteraction(for favourite: CarFavouriteItem) {
        guard
            Self.canDonateInteractions(in: bundle.infoDictionary ?? [:]),
            hasRuntimeSiriEntitlement()
        else {
            return
        }
        let handle = INPersonHandle(value: favourite.number, type: .phoneNumber)
        let person = INPerson(
            personHandle: handle,
            nameComponents: nil,
            displayName: favourite.name,
            image: nil,
            contactIdentifier: nil,
            customIdentifier: favourite.id
        )
        let intent = INStartCallIntent(
            callRecordFilter: nil,
            callRecordToCallBack: nil,
            audioRoute: .unknown,
            destinationType: .normal,
            contacts: [person],
            callCapability: .audioCall
        )
        let interaction = INInteraction(intent: intent, response: nil)
        interaction.direction = .outgoing
        interaction.donate(completion: nil)
    }
}

enum SiriContactMatchOutcome: Equatable {
    case needsValue
    case resolved(CarFavouriteItem)
    case disambiguation([CarFavouriteItem])
    case passthrough(String)
}

/// Handles Siri "Call Lea with NeoPBX" (`INStartCallIntent`) requests and
/// contact donations behind the same `CarDataStore` call stream used by CarPlay.
final class NeoPbxStartCallIntentHandler: NSObject, INStartCallIntentHandling {
    private let store: CarDataStore
    private let donationSink: SiriDonationSink

    init(
        store: CarDataStore = .shared,
        donationSink: SiriDonationSink = SystemSiriDonationSink()
    ) {
        self.store = store
        self.donationSink = donationSink
        super.init()
    }

    func donateContacts(_ contacts: [CarFavouriteItem]) {
        let speakables: [INSpeakableString] = contacts.compactMap { contact in
            let name = contact.name.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !contact.id.isEmpty, !name.isEmpty else {
                return nil
            }
            return INSpeakableString(
                vocabularyIdentifier: contact.id,
                spokenPhrase: name,
                pronunciationHint: nil
            )
        }
        donationSink.setContactNames(speakables)

        for contact in contacts.prefix(5) where !contact.number.isEmpty {
            donationSink.donateCallInteraction(for: contact)
        }
    }

    func resolveContactOutcome(
        for person: INPerson,
        in contacts: [CarFavouriteItem]
    ) -> SiriContactMatchOutcome {
        if let handleValue = person.personHandle?.value?.trimmingCharacters(in: .whitespacesAndNewlines),
           !handleValue.isEmpty {
            return .passthrough(handleValue)
        }
        let query = person.displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else {
            return .needsValue
        }
        let matches = matchContacts(query: query, in: contacts)
        switch matches.count {
        case 1:
            return .resolved(matches[0])
        case 2...:
            return .disambiguation(matches)
        default:
            return .passthrough(query)
        }
    }

    func resolveContacts(
        for intent: INStartCallIntent,
        with completion: @escaping ([INStartCallContactResolutionResult]) -> Void
    ) {
        guard store.isCallAllowedBySnapshot() else {
            completion([.unsupported()])
            return
        }
        guard let requested = intent.contacts, !requested.isEmpty else {
            completion([.needsValue()])
            return
        }

        let known = knownContacts()
        let results: [INStartCallContactResolutionResult] = requested.map { person in
            switch resolveContactOutcome(for: person, in: known) {
            case .needsValue:
                return .needsValue()
            case .resolved(let match):
                return .success(with: makePerson(from: match))
            case .disambiguation(let matches):
                return .disambiguation(with: matches.map(makePerson(from:)))
            case .passthrough:
                return .success(with: person)
            }
        }
        completion(results)
    }

    func handle(
        intent: INStartCallIntent,
        completion: @escaping (INStartCallIntentResponse) -> Void
    ) {
        guard store.isCallAllowedBySnapshot() else {
            completion(INStartCallIntentResponse(code: .failureRequiringAppLaunch, userActivity: nil))
            return
        }
        guard let request = buildCallRequest(from: intent) else {
            completion(INStartCallIntentResponse(code: .failure, userActivity: nil))
            return
        }

        store.enqueueOrDispatchCall(request)
        let activity = NSUserActivity(activityType: NSStringFromClass(INStartCallIntent.self))
        completion(INStartCallIntentResponse(code: .continueInApp, userActivity: activity))
    }

    func handleUserActivity(_ userActivity: NSUserActivity) -> Bool {
        guard store.isCallAllowedBySnapshot() else {
            return false
        }
        guard let intent = userActivity.interaction?.intent as? INStartCallIntent else {
            return false
        }
        guard let request = buildCallRequest(from: intent) else {
            return false
        }
        store.enqueueOrDispatchCall(request)
        return true
    }

    func buildCallRequest(from intent: INStartCallIntent) -> CarCallRequestItem? {
        guard let contact = intent.contacts?.first else {
            return nil
        }

        let known = knownContacts()
        let rawNumber = contact.personHandle?.value?.trimmingCharacters(in: .whitespacesAndNewlines)
        let rawName = contact.displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        let customId = contact.customIdentifier?.trimmingCharacters(in: .whitespacesAndNewlines)

        if let id = customId, let found = known.first(where: { $0.id == id }) {
            return CarCallRequestItem(
                number: (rawNumber?.isEmpty == false) ? rawNumber : found.number,
                personName: found.name,
                contactId: found.id,
                phoneSystemId: found.phoneSystemId,
                origin: .siri
            )
        }

        if let number = rawNumber, !number.isEmpty {
            let matched = known.first(where: { $0.number == number })
            return CarCallRequestItem(
                number: number,
                personName: rawName.isEmpty ? matched?.name : rawName,
                contactId: matched?.id,
                phoneSystemId: matched?.phoneSystemId,
                origin: .siri
            )
        }

        if !rawName.isEmpty {
            let matches = matchContacts(query: rawName, in: known)
            if matches.count == 1 {
                let matched = matches[0]
                return CarCallRequestItem(
                    number: matched.number,
                    personName: matched.name,
                    contactId: matched.id,
                    phoneSystemId: matched.phoneSystemId,
                    origin: .siri
                )
            }
            return CarCallRequestItem(
                number: nil,
                personName: rawName,
                contactId: nil,
                phoneSystemId: nil,
                origin: .siri
            )
        }

        return nil
    }

    private func knownContacts() -> [CarFavouriteItem] {
        let donated = store.currentDonatedContacts()
        return donated.isEmpty ? store.currentSnapshot().favourites : donated
    }

    private func matchContacts(query: String, in contacts: [CarFavouriteItem]) -> [CarFavouriteItem] {
        let lower = query.lowercased()
        let exact = contacts.filter { $0.name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == lower }
        if !exact.isEmpty {
            return exact
        }
        return contacts.filter { contact in
            let candidate = contact.name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            return candidate.hasPrefix(lower + " ") || candidate == lower
        }
    }

    private func makePerson(from favourite: CarFavouriteItem) -> INPerson {
        let handle = INPersonHandle(value: favourite.number, type: .phoneNumber)
        return INPerson(
            personHandle: handle,
            nameComponents: nil,
            displayName: favourite.name,
            image: nil,
            contactIdentifier: nil,
            customIdentifier: favourite.id
        )
    }
}
#endif
