import Foundation

#if canImport(Intents)
import Intents

/// Abstraction over SiriKit contact vocabulary and interaction donations so
/// donations can be verified in unit tests without an Apple Developer account.
protocol SiriDonationSink {
    func setContactNames(_ names: [INSpeakableString])
    func donateCallInteraction(for favourite: WireFavourite)
}

final class SystemSiriDonationSink: SiriDonationSink {
    static let siriEnabledFlagKey = "NeoPbxSiriEnabled"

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

    func setContactNames(_ names: [INSpeakableString]) {
        // INVocabulary requires com.apple.developer.siri and NSSiriUsageDescription;
        // calling it on builds without that entitlement aborts the process.
        guard Self.canDonateVocabulary(in: bundle.infoDictionary ?? [:]) else {
            return
        }
        let ordered = NSOrderedSet(array: names)
        INVocabulary.shared().setVocabulary(ordered, of: .contactName)
    }

    func donateCallInteraction(for favourite: WireFavourite) {
        guard Self.canDonateInteractions(in: bundle.infoDictionary ?? [:]) else {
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

/// Handles Siri "Call Lea with NeoPBX" (`INStartCallIntent`) requests and
/// contact donations behind the same [CarDataStore] call stream used by CarPlay.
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

    func donateContacts(_ contacts: [WireFavourite]) {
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

    func resolveContacts(
        for intent: INStartCallIntent,
        with completion: @escaping ([INStartCallContactResolutionResult]) -> Void
    ) {
        guard let requested = intent.contacts, !requested.isEmpty else {
            completion([.needsValue()])
            return
        }

        let known = knownContacts()
        let results: [INStartCallContactResolutionResult] = requested.map { person in
            if let handleValue = person.personHandle?.value, !handleValue.isEmpty {
                return .success(with: person)
            }
            let query = person.displayName.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !query.isEmpty else {
                return .needsValue()
            }
            let matches = matchContacts(query: query, in: known)
            switch matches.count {
            case 1:
                return .success(with: makePerson(from: matches[0]))
            case 2...:
                return .disambiguation(with: matches.map(makePerson(from:)))
            default:
                // Pass spoken name through so the Dart app can search the full directory.
                return .success(with: person)
            }
        }
        completion(results)
    }

    func handle(
        intent: INStartCallIntent,
        completion: @escaping (INStartCallIntentResponse) -> Void
    ) {
        guard let request = buildCallRequest(from: intent) else {
            completion(INStartCallIntentResponse(code: .failure, userActivity: nil))
            return
        }

        store.enqueueOrDispatchCall(request)
        let activity = NSUserActivity(activityType: NSStringFromClass(INStartCallIntent.self))
        completion(INStartCallIntentResponse(code: .continueInApp, userActivity: activity))
    }

    func handleUserActivity(_ userActivity: NSUserActivity) -> Bool {
        guard let intent = userActivity.interaction?.intent as? INStartCallIntent else {
            return false
        }
        guard let request = buildCallRequest(from: intent) else {
            return false
        }
        store.enqueueOrDispatchCall(request)
        return true
    }

    func buildCallRequest(from intent: INStartCallIntent) -> WireCallRequest? {
        guard let contact = intent.contacts?.first else {
            return nil
        }

        let known = knownContacts()
        let rawNumber = contact.personHandle?.value?.trimmingCharacters(in: .whitespacesAndNewlines)
        let rawName = contact.displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        let customId = contact.customIdentifier?.trimmingCharacters(in: .whitespacesAndNewlines)

        if let id = customId, let found = known.first(where: { $0.id == id }) {
            return WireCallRequest(
                number: (rawNumber?.isEmpty == false) ? rawNumber : found.number,
                personName: found.name,
                contactId: found.id,
                phoneSystemId: found.phoneSystemId,
                origin: .siri
            )
        }

        if let number = rawNumber, !number.isEmpty {
            let matched = known.first(where: { $0.number == number })
            return WireCallRequest(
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
                return WireCallRequest(
                    number: matched.number,
                    personName: matched.name,
                    contactId: matched.id,
                    phoneSystemId: matched.phoneSystemId,
                    origin: .siri
                )
            }
            return WireCallRequest(
                number: nil,
                personName: rawName,
                contactId: nil,
                phoneSystemId: nil,
                origin: .siri
            )
        }

        return nil
    }

    private func knownContacts() -> [WireFavourite] {
        let donated = store.currentDonatedContacts()
        return donated.isEmpty ? store.currentSnapshot().favourites : donated
    }

    private func matchContacts(query: String, in contacts: [WireFavourite]) -> [WireFavourite] {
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

    private func makePerson(from favourite: WireFavourite) -> INPerson {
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
