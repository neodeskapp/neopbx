import CarPlay
import Intents
import Testing
import UIKit

@testable import neopbx_car

private final class FakeCarPlayInterfaceController: CarPlayInterfaceControlling {
    var rootTemplate: CPTemplate?
    var pushedTemplates: [CPTemplate] = []

    var templateDepth: Int {
        return (rootTemplate == nil ? 0 : 1) + pushedTemplates.count
    }

    func setRoot(_ template: CPTemplate, animated: Bool) {
        rootTemplate = template
        pushedTemplates.removeAll()
    }

    func push(_ template: CPTemplate, animated: Bool) {
        pushedTemplates.append(template)
    }
}

private final class RecordingSiriDonationSink: SiriDonationSink {
    var donatedNames: [String] = []
    var donatedInteractions: [String] = []

    func setContactNames(_ names: [INSpeakableString]) {
        donatedNames = names.map(\.spokenPhrase)
    }

    func donateCallInteraction(for favourite: WireFavourite) {
        donatedInteractions.append(favourite.id)
    }
}

private func makeSampleSnapshot(
    signedIn: Bool = true,
    strings: WireCarStrings = CarDataStore.defaultEnglishStrings(),
    extraPhoneSystem: Bool = false
) -> WireCarSnapshot {
    let secondSystemId = extraPhoneSystem ? "branch-hamburg" : "fernhill"
    let secondSystemName = extraPhoneSystem ? "Hamburg office" : "Fernhill IT"

    return WireCarSnapshot(
        favourites: [
            WireFavourite(
                id: "fav-lea",
                name: "Lea Brandt",
                number: "+49 30 23125 202",
                additionalNumbers: [],
                phoneSystemId: "fernhill",
                phoneSystemName: "Fernhill IT",
                subtitle: nil
            ),
            WireFavourite(
                id: "fav-ben",
                name: "Ben Schulz",
                number: "+49 30 23125 203",
                additionalNumbers: [
                    WirePhoneNumber(label: "Mobile", number: "+49 30 23125 503"),
                    WirePhoneNumber(label: "Extension", number: "203"),
                ],
                phoneSystemId: secondSystemId,
                phoneSystemName: secondSystemName,
                subtitle: "Support"
            ),
        ],
        recentCalls: [
            WireRecentCall(
                id: "rc-1",
                name: "Jonas Weber",
                number: "030 23125 234",
                time: "09:42",
                duration: nil,
                direction: .missed,
                phoneSystemId: "fernhill",
                phoneSystemName: "Fernhill IT",
                contactId: "contact-jonas",
                additionalNumbers: []
            ),
        ],
        voicemails: [
            WireVoicemail(
                id: "vm-1",
                name: "Klara Hoffmann",
                number: "+49 30 23125 417",
                time: "08:15",
                duration: "00:48",
                phoneSystemId: "fernhill",
                phoneSystemName: "Fernhill IT",
                heard: false
            ),
        ],
        languageCode: "en",
        signedIn: signedIn,
        strings: strings
    )
}

@MainActor
struct RunnerTests {

    @Test func defaultBuildHasCarPlayDisabledAndNoDeclaredScene() throws {
        let config = CarPlayConfiguration.fromBundle(.main)
        #expect(config.isCarPlayEnabled == false)
        #expect(config.hasDeclaredCarPlayScene == false)

        let plugin = NeopbxCarPlugin(
            store: CarDataStore(),
            configurationProvider: { config }
        )
        let caps = try plugin.getCapabilities()
        #expect(caps.platform == .carPlay)
        #expect(caps.carUiEnabled == false)
        #expect(caps.keypadAllowed == false)
        #expect(caps.voiceCallingSupported == true)
        #expect(caps.maxTabs == 3)
    }

    @Test func disabledBuildSettingAttachesNoScene() {
        let store = CarDataStore()
        store.updateSnapshot(makeSampleSnapshot())
        let fakeController = FakeCarPlayInterfaceController()
        let coordinator = CarPlaySceneCoordinator(
            configuration: .disabled,
            store: store
        )

        let root = coordinator.connect(interfaceController: fakeController)
        #expect(root == nil)
        #expect(coordinator.isSceneActive == false)
        #expect(fakeController.rootTemplate == nil)
        #expect(store.currentDrivingState().connected == false)
    }

    @Test func enabledInfoPlistActivatesSceneAndEnforcesStackDepth() {
        let enabledInfo: [String: Any] = [
            CarPlayConfiguration.infoPlistFlagKey: true,
            "UIApplicationSceneManifest": [
                "UISceneConfigurations": [
                    CarPlayConfiguration.sceneRoleKey: [
                        [
                            "UISceneClassName": "CPTemplateApplicationScene",
                            "UISceneDelegateClassName": "NeoPbxCarPlaySceneDelegate",
                        ]
                    ]
                ]
            ],
        ]
        let config = CarPlayConfiguration.fromInfoDictionary(enabledInfo)
        #expect(config.isCarPlayEnabled == true)
        #expect(config.hasDeclaredCarPlayScene == true)

        let store = CarDataStore()
        let snapshot = makeSampleSnapshot()
        store.updateSnapshot(snapshot)

        let fakeController = FakeCarPlayInterfaceController()
        let coordinator = CarPlaySceneCoordinator(
            configuration: config,
            store: store,
            maxItemsProvider: { 12 },
            maxTabsProvider: { 3 }
        )

        let root = coordinator.connect(interfaceController: fakeController)
        #expect(root is CPTabBarTemplate)
        #expect(coordinator.isSceneActive == true)
        #expect(store.currentDrivingState().connected == true)
        #expect(store.currentDrivingState().platform == .carPlay)

        // Pushing repeatedly must never exceed CarPlay's depth limit of 5.
        let ben = snapshot.favourites[1]
        for _ in 0..<8 {
            coordinator.openContact(ben)
        }
        #expect(fakeController.templateDepth == CarFormatting.maxTemplateDepth)

        coordinator.disconnect()
        #expect(coordinator.isSceneActive == false)
        #expect(store.currentDrivingState().connected == false)
    }

    @Test func signedOutBuildsEmptySignInTemplate() {
        let root = CarPlayTemplateBuilder.buildRootTemplate(
            snapshot: makeSampleSnapshot(signedIn: false),
            maxItems: 12,
            maxTabs: 3,
            onSelectCall: { _ in },
            onOpenContact: { _ in },
            onSelectVoicemail: { _ in }
        )

        let list = root as? CPListTemplate
        #expect(list != nil)
        #expect(list?.sections.isEmpty == true)
        #expect(list?.emptyViewTitleVariants == ["Sign in on your phone"])
        #expect(list?.emptyViewSubtitleVariants == ["Open NeoPBX on your phone to sign in."])
    }

    @Test func buildsThreeTabsContactScreenAndDispatchesIntents() {
        let snapshot = makeSampleSnapshot(extraPhoneSystem: true)
        var dispatchedCalls: [WireCallRequest] = []
        var openedContacts: [WireFavourite] = []
        var dispatchedVoicemails: [WireVoicemailRequest] = []

        let root = CarPlayTemplateBuilder.buildRootTemplate(
            snapshot: snapshot,
            maxItems: 12,
            maxTabs: 3,
            onSelectCall: { dispatchedCalls.append($0) },
            onOpenContact: { openedContacts.append($0) },
            onSelectVoicemail: { dispatchedVoicemails.append($0) }
        )

        let tabBar = root as? CPTabBarTemplate
        #expect(tabBar != nil)
        #expect(tabBar?.templates.count == 3)

        let favTab = tabBar?.templates[0] as? CPListTemplate
        let recentTab = tabBar?.templates[1] as? CPListTemplate
        let vmTab = tabBar?.templates[2] as? CPListTemplate
        #expect(favTab?.tabTitle == "Favourites")
        #expect(recentTab?.tabTitle == "Recent calls")
        #expect(vmTab?.tabTitle == "Voicemail")

        // Single-number favourite calls immediately.
        let leaItem = favTab?.sections.first?.items[0] as? CPListItem
        #expect(leaItem?.text == "Lea Brandt")
        #expect(leaItem?.detailText == "+49 30 23125 202, Fernhill IT")
        #expect(leaItem?.detailText?.contains("·") == false)
        if let leaItem {
            leaItem.handler?(leaItem) {}
        }
        #expect(dispatchedCalls.count == 1)
        #expect(dispatchedCalls[0].number == "+49 30 23125 202")
        #expect(dispatchedCalls[0].phoneSystemId == "fernhill")
        #expect(dispatchedCalls[0].origin == .carPlay)

        // Multi-number favourite opens contact template and numbers list.
        let benItem = favTab?.sections.first?.items[1] as? CPListItem
        if let benItem {
            benItem.handler?(benItem) {}
        }
        #expect(openedContacts.count == 1)
        #expect(openedContacts[0].id == "fav-ben")

        let contactTemplate = CarPlayTemplateBuilder.buildContactTemplate(
            favourite: openedContacts[0],
            strings: snapshot.strings,
            onSelectCall: { dispatchedCalls.append($0) },
            onShowAllNumbers: { _ in }
        )
        #expect(contactTemplate.contact.name == "Ben Schulz")
        #expect(contactTemplate.contact.actions?.count == 2)
        #expect(contactTemplate.contact.actions?.first is CPContactCallButton)

        let numbersList = CarPlayTemplateBuilder.buildNumbersListTemplate(
            favourite: openedContacts[0],
            strings: snapshot.strings,
            onSelectCall: { dispatchedCalls.append($0) }
        )
        #expect(numbersList.sections.first?.items.count == 3)
        let mobileRow = numbersList.sections.first?.items[1] as? CPListItem
        #expect(mobileRow?.text == "+49 30 23125 503")
        if let mobileRow {
            mobileRow.handler?(mobileRow) {}
        }
        #expect(dispatchedCalls.last?.number == "+49 30 23125 503")
        #expect(dispatchedCalls.last?.phoneSystemId == "branch-hamburg")

        // Recent call row dispatches call.
        let recentItem = recentTab?.sections.first?.items[0] as? CPListItem
        #expect(recentItem?.text == "Jonas Weber")
        #expect(recentItem?.detailText == "Missed, 030 23125 234, 09:42, Fernhill IT")
        if let recentItem {
            recentItem.handler?(recentItem) {}
        }
        #expect(dispatchedCalls.last?.number == "030 23125 234")

        // Voicemail row dispatches playback request.
        let vmItem = vmTab?.sections.first?.items[0] as? CPListItem
        #expect(vmItem?.text == "Klara Hoffmann")
        #expect(vmItem?.detailText == "New, 08:15, 00:48, Fernhill IT")
        if let vmItem {
            vmItem.handler?(vmItem) {}
        }
        #expect(dispatchedVoicemails.count == 1)
        #expect(dispatchedVoicemails[0].voicemailId == "vm-1")
        #expect(dispatchedVoicemails[0].origin == .carPlay)
    }

    @Test func enforcesItemAndTabLimits() {
        let manyFavourites = (0..<25).map { i in
            WireFavourite(
                id: "fav-\(i)",
                name: "Colleague \(i)",
                number: "+49 30 23125 \(100 + i)",
                additionalNumbers: [],
                phoneSystemId: "fernhill",
                phoneSystemName: "Fernhill IT",
                subtitle: nil
            )
        }
        let snapshot = WireCarSnapshot(
            favourites: manyFavourites,
            recentCalls: [],
            voicemails: [],
            languageCode: "en",
            signedIn: true,
            strings: CarDataStore.defaultEnglishStrings()
        )

        let capped6 = CarPlayTemplateBuilder.buildRootTemplate(
            snapshot: snapshot,
            maxItems: 6,
            maxTabs: 3,
            onSelectCall: { _ in },
            onOpenContact: { _ in },
            onSelectVoicemail: { _ in }
        ) as? CPTabBarTemplate
        let fav6 = capped6?.templates[0] as? CPListTemplate
        #expect(fav6?.sections.first?.items.count == 6)

        // Hard cap stays at 12 even if a host reports 50.
        let cappedHard = CarPlayTemplateBuilder.buildRootTemplate(
            snapshot: snapshot,
            maxItems: 50,
            maxTabs: 2,
            onSelectCall: { _ in },
            onOpenContact: { _ in },
            onSelectVoicemail: { _ in }
        ) as? CPTabBarTemplate
        #expect(cappedHard?.templates.count == 2)
        let favHard = cappedHard?.templates[0] as? CPListTemplate
        #expect(favHard?.sections.first?.items.count == 12)
    }

    @Test func siriIntentResolvesDonatesAndDispatchesCall() async {
        let store = CarDataStore()
        let sink = RecordingSiriDonationSink()
        let handler = NeoPbxStartCallIntentHandler(store: store, donationSink: sink)

        let contacts = [
            WireFavourite(
                id: "fav-lea",
                name: "Lea Brandt",
                number: "+49 30 23125 202",
                additionalNumbers: [],
                phoneSystemId: "fernhill",
                phoneSystemName: "Fernhill IT",
                subtitle: nil
            ),
            WireFavourite(
                id: "fav-jonas-1",
                name: "Jonas Weber",
                number: "+49 30 23125 234",
                additionalNumbers: [],
                phoneSystemId: "fernhill",
                phoneSystemName: "Fernhill IT",
                subtitle: nil
            ),
            WireFavourite(
                id: "fav-jonas-2",
                name: "Jonas Klein",
                number: "+49 30 23125 235",
                additionalNumbers: [],
                phoneSystemId: "fernhill",
                phoneSystemName: "Fernhill IT",
                subtitle: nil
            ),
        ]
        store.updateDonatedContacts(contacts)
        handler.donateContacts(contacts)

        #expect(sink.donatedNames == ["Lea Brandt", "Jonas Weber", "Jonas Klein"])
        #expect(sink.donatedInteractions == ["fav-lea", "fav-jonas-1", "fav-jonas-2"])

        // Unique first-name match resolves and dispatches.
        let spokenLea = INPerson(
            personHandle: INPersonHandle(value: "", type: .unknown),
            nameComponents: nil,
            displayName: "Lea",
            image: nil,
            contactIdentifier: nil,
            customIdentifier: nil
        )
        let leaIntent = INStartCallIntent(
            callRecordFilter: nil,
            callRecordToCallBack: nil,
            audioRoute: .unknown,
            destinationType: .normal,
            contacts: [spokenLea],
            callCapability: .audioCall
        )

        let response = await withCheckedContinuation { continuation in
            handler.handle(intent: leaIntent) { result in
                continuation.resume(returning: result)
            }
        }
        #expect(response.code == .continueInApp)

        let requests = store.takePendingCallRequests()
        #expect(requests.count == 1)
        #expect(requests[0].number == "+49 30 23125 202")
        #expect(requests[0].personName == "Lea Brandt")
        #expect(requests[0].phoneSystemId == "fernhill")
        #expect(requests[0].origin == .siri)

        // Ambiguous first name asks Siri to disambiguate.
        let spokenJonas = INPerson(
            personHandle: INPersonHandle(value: "", type: .unknown),
            nameComponents: nil,
            displayName: "Jonas",
            image: nil,
            contactIdentifier: nil,
            customIdentifier: nil
        )
        let jonasIntent = INStartCallIntent(
            callRecordFilter: nil,
            callRecordToCallBack: nil,
            audioRoute: .unknown,
            destinationType: .normal,
            contacts: [spokenJonas],
            callCapability: .audioCall
        )
        let resolution = await withCheckedContinuation { continuation in
            handler.resolveContacts(for: jonasIntent) { results in
                continuation.resume(returning: results)
            }
        }
        #expect(resolution.count == 1)
    }

    @Test func defaultBuildSkipsSystemSiriDonationsWithoutEntitlementFlag() {
        let defaultInfo = Bundle.main.infoDictionary ?? [:]
        #expect(SystemSiriDonationSink.canDonateVocabulary(in: defaultInfo) == false)
        #expect(SystemSiriDonationSink.canDonateInteractions(in: defaultInfo) == false)

        // Calling the system sink on the default build must not touch INVocabulary
        // or abort when com.apple.developer.siri is absent.
        let sink = SystemSiriDonationSink(bundle: .main)
        let lea = makeSampleSnapshot().favourites[0]
        sink.setContactNames([
            INSpeakableString(
                vocabularyIdentifier: lea.id,
                spokenPhrase: lea.name,
                pronunciationHint: nil
            )
        ])
        sink.donateCallInteraction(for: lea)

        let enabledInfo: [String: Any] = [
            SystemSiriDonationSink.siriEnabledFlagKey: true,
            "NSSiriUsageDescription": "Use Siri to start calls with NeoPBX.",
            "NSUserActivityTypes": ["INStartCallIntent"],
        ]
        #expect(SystemSiriDonationSink.canDonateVocabulary(in: enabledInfo) == true)
        #expect(SystemSiriDonationSink.canDonateInteractions(in: enabledInfo) == true)
    }
}
