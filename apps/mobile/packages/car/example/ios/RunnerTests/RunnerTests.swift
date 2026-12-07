import Testing
import UIKit

@testable import neopbx_car

#if NEOPBX_CARPLAY_ENABLED
import CarPlay
import Intents
@testable import Runner

private final class FakeCarPlayInterfaceController: CarPlayInterfaceControlling {
    var rootTemplate: CPTemplate?
    var pushedTemplates: [CPTemplate] = []
    var updatedTabTemplates: [CPTemplate]?

    var templateDepth: Int {
        return (rootTemplate == nil ? 0 : 1) + pushedTemplates.count
    }

    func setRoot(_ template: CPTemplate, animated: Bool) {
        rootTemplate = template
        pushedTemplates.removeAll()
        updatedTabTemplates = nil
    }

    func push(_ template: CPTemplate, animated: Bool) {
        pushedTemplates.append(template)
    }

    func updateTabBar(_ tabBar: CPTabBarTemplate, templates: [CPTemplate]) {
        updatedTabTemplates = templates
        tabBar.updateTemplates(templates)
    }
}

private final class RecordingSiriDonationSink: SiriDonationSink {
    var donatedNames: [String] = []
    var donatedInteractions: [String] = []

    func setContactNames(_ names: [INSpeakableString]) {
        donatedNames = names.map(\.spokenPhrase)
    }

    func donateCallInteraction(for favourite: CarFavouriteItem) {
        donatedInteractions.append(favourite.id)
    }
}
#endif

private func makeSampleSnapshot(
    signedIn: Bool = true,
    locked: Bool = false,
    strings: CarStringsItem = CarDataStore.defaultEnglishStrings(),
    extraPhoneSystem: Bool = false
) -> CarSnapshotItem {
    let secondSystemId = extraPhoneSystem ? "branch-hamburg" : "fernhill"
    let secondSystemName = extraPhoneSystem ? "Hamburg office" : "Fernhill IT"

    return CarSnapshotItem(
        favourites: [
            CarFavouriteItem(
                id: "fav-lea",
                name: "Lea Brandt",
                number: "+49 30 23125 202",
                additionalNumbers: [],
                phoneSystemId: "fernhill",
                phoneSystemName: "Fernhill IT",
                subtitle: nil
            ),
            CarFavouriteItem(
                id: "fav-ben",
                name: "Ben Schulz",
                number: "+49 30 23125 203",
                additionalNumbers: [
                    CarPhoneNumberItem(label: "Mobile", number: "+49 30 23125 503"),
                    CarPhoneNumberItem(label: "Extension", number: "203"),
                ],
                phoneSystemId: secondSystemId,
                phoneSystemName: secondSystemName,
                subtitle: "Support"
            ),
        ],
        recentCalls: [
            CarRecentCallItem(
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
            CarVoicemailItem(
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
        locked: locked,
        strings: strings
    )
}

@MainActor
struct RunnerTests {

    @Test func formattingStoreAndLockGuardsBehaveCorrectly() {
        let singleSystem = makeSampleSnapshot(extraPhoneSystem: false)
        #expect(CarFormatting.hasMultiplePhoneSystems(singleSystem) == false)
        #expect(
            CarFormatting.favouriteSubtitle(singleSystem.favourites[0], showPhoneSystem: false)
                == "+49 30 23125 202"
        )

        let multiSystem = makeSampleSnapshot(extraPhoneSystem: true)
        #expect(CarFormatting.hasMultiplePhoneSystems(multiSystem) == true)
        #expect(
            CarFormatting.favouriteSubtitle(multiSystem.favourites[0], showPhoneSystem: true)
                == "+49 30 23125 202, Fernhill IT"
        )

        let sixNumberPerson = CarFavouriteItem(
            id: "fav-many",
            name: "Mira Lindner",
            number: "+49 30 23125 210",
            additionalNumbers: (1...5).map { i in
                CarPhoneNumberItem(label: "Line \(i)", number: "+49 30 23125 \(210 + i)")
            },
            phoneSystemId: "fernhill",
            phoneSystemName: "Fernhill IT",
            subtitle: nil
        )
        #expect(
            CarFormatting.allNumbers(
                for: sixNumberPerson,
                strings: CarDataStore.defaultEnglishStrings()
            ).count == 4
        )

        let store = CarDataStore()
        // Cold start before first Dart snapshot allows queueing initial voice call.
        #expect(store.isCallAllowedBySnapshot() == true)

        store.updateSnapshot(makeSampleSnapshot(signedIn: true, locked: true))
        #expect(store.isCallAllowedBySnapshot() == false)

        store.updateSnapshot(makeSampleSnapshot(signedIn: false, locked: false))
        #expect(store.isCallAllowedBySnapshot() == false)

        store.updateSnapshot(makeSampleSnapshot(signedIn: true, locked: false))
        #expect(store.isCallAllowedBySnapshot() == true)

        store.updatePhoneLocked(true)
        #expect(store.currentDrivingState().phoneLocked == true)
    }

    #if !NEOPBX_CARPLAY_ENABLED
    @Test func defaultBuildOmitsCarPlaySceneSiriAndHostIntegration() throws {
        let info = Bundle.main.infoDictionary ?? [:]
        let config = CarPlayConfiguration.fromInfoDictionary(info)
        #expect(config.isCarPlayEnabled == false)
        #expect(config.hasDeclaredCarPlayScene == false)
        #expect(config.isSiriEnabled == false)
        #expect(info["INIntentsSupported"] == nil)
        #expect(info["NSSiriUsageDescription"] == nil)
        #expect(info["NSUserActivityTypes"] == nil)
        #expect(NSClassFromString("NeoPbxCarPlaySceneDelegate") == nil)
        #expect(CarDataStore.shared.currentHostIntegration() == nil)

        let plugin = NeopbxCarPlugin(
            store: CarDataStore(),
            configurationProvider: { config }
        )
        let caps = try plugin.getCapabilities()
        #expect(caps.platform == .carPlay)
        #expect(caps.carUiEnabled == false)
        #expect(caps.keypadAllowed == false)
        #expect(caps.voiceCallingSupported == false)
        #expect(caps.maxTabs == 3)
    }
    #endif

    #if NEOPBX_CARPLAY_ENABLED
    @Test func enabledBuildDeclaresCarPlaySceneAndSiriCapabilities() throws {
        let info = Bundle.main.infoDictionary ?? [:]
        let config = CarPlayConfiguration.fromInfoDictionary(info)
        #expect(config.isCarPlayEnabled == true)
        #expect(config.hasDeclaredCarPlayScene == true)
        #expect(config.isSiriEnabled == true)
        #expect(NSClassFromString("NeoPbxCarPlaySceneDelegate") != nil)
        #expect(CarDataStore.shared.currentHostIntegration() != nil)

        let plugin = NeopbxCarPlugin(
            store: CarDataStore(),
            configurationProvider: { config }
        )
        let caps = try plugin.getCapabilities()
        #expect(caps.carUiEnabled == true)
        #expect(caps.keypadAllowed == false)
        #expect(caps.voiceCallingSupported == true)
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

    @Test func coordinatorPreservesStackOnRefreshEnforcesDepthAndReportsDriving() {
        let store = CarDataStore()
        let snapshot = makeSampleSnapshot()
        store.updateSnapshot(snapshot)

        let fakeController = FakeCarPlayInterfaceController()
        let coordinator = CarPlaySceneCoordinator(
            configuration: .enabled,
            store: store,
            maxItemsProvider: { 12 },
            maxTabsProvider: { 3 }
        )

        let root = coordinator.connect(
            interfaceController: fakeController,
            initialDrivingRestricted: false
        )
        #expect(root is CPTabBarTemplate)
        #expect(coordinator.isSceneActive == true)
        #expect(store.currentDrivingState().connected == true)
        #expect(store.currentDrivingState().driving == false)

        coordinator.updateDrivingRestriction(true)
        #expect(store.currentDrivingState().driving == true)
        coordinator.updateDrivingRestriction(false)
        #expect(store.currentDrivingState().driving == false)

        // Push contact template, then refresh root: pushed stack must survive via updateTabBar.
        let ben = snapshot.favourites[1]
        coordinator.openContact(ben)
        #expect(fakeController.pushedTemplates.count == 1)
        coordinator.refreshRootTemplate()
        #expect(fakeController.pushedTemplates.count == 1)
        #expect(fakeController.updatedTabTemplates?.count == 3)

        // Pushing repeatedly must never exceed CarPlay's depth limit of 5.
        for _ in 0..<8 {
            coordinator.openContact(ben)
        }
        #expect(fakeController.templateDepth == CarFormatting.maxTemplateDepth)

        coordinator.disconnect()
        #expect(coordinator.isSceneActive == false)
        #expect(store.currentDrivingState().connected == false)
    }

    @Test func signedOutAndLockedSnapshotsHidePrivateLists() {
        let signedOutRoot = CarPlayTemplateBuilder.buildRootTemplate(
            snapshot: makeSampleSnapshot(signedIn: false),
            maxItems: 12,
            maxTabs: 3,
            onSelectCall: { _ in },
            onOpenContact: { _ in },
            onSelectVoicemail: { _ in }
        ) as? CPListTemplate
        #expect(signedOutRoot != nil)
        #expect(signedOutRoot?.sections.isEmpty == true)
        #expect(signedOutRoot?.emptyViewTitleVariants == ["Sign in on your phone"])
        #expect(signedOutRoot?.emptyViewSubtitleVariants == ["Open NeoPBX on your phone to sign in."])

        let lockedRoot = CarPlayTemplateBuilder.buildRootTemplate(
            snapshot: makeSampleSnapshot(signedIn: true, locked: true),
            maxItems: 12,
            maxTabs: 3,
            onSelectCall: { _ in },
            onOpenContact: { _ in },
            onSelectVoicemail: { _ in }
        ) as? CPListTemplate
        #expect(lockedRoot != nil)
        #expect(lockedRoot?.sections.isEmpty == true)
        #expect(lockedRoot?.emptyViewTitleVariants == ["NeoPBX is locked"])
        #expect(
            lockedRoot?.emptyViewSubtitleVariants
                == ["Open NeoPBX on your phone when parked to unlock."]
        )
    }

    @Test func buildsThreeTabsContactScreenAndDispatchesIntents() {
        let snapshot = makeSampleSnapshot(extraPhoneSystem: true)
        var dispatchedCalls: [CarCallRequestItem] = []
        var openedContacts: [CarFavouriteItem] = []
        var dispatchedVoicemails: [CarVoicemailRequestItem] = []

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
        #expect(favTab?.emptyViewTitleVariants == ["No favourites"])
        #expect(recentTab?.emptyViewTitleVariants == ["No recent calls"])
        #expect(vmTab?.emptyViewTitleVariants == ["No voicemail"])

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

    @Test func enforcesItemAndTabLimitsAcrossAllThreeTabs() {
        let manyFavourites = (0..<25).map { i in
            CarFavouriteItem(
                id: "fav-\(i)",
                name: "Colleague \(i)",
                number: "+49 30 23125 \(100 + i)",
                additionalNumbers: [],
                phoneSystemId: "fernhill",
                phoneSystemName: "Fernhill IT",
                subtitle: nil
            )
        }
        let manyCalls = (0..<25).map { i in
            CarRecentCallItem(
                id: "rc-\(i)",
                name: "Caller \(i)",
                number: "030 23125 \(300 + i)",
                time: "09:15",
                duration: nil,
                direction: .incoming,
                phoneSystemId: "fernhill",
                phoneSystemName: "Fernhill IT",
                contactId: nil,
                additionalNumbers: []
            )
        }
        let manyVoicemails = (0..<25).map { i in
            CarVoicemailItem(
                id: "vm-\(i)",
                name: "Sender \(i)",
                number: "+49 30 23125 \(400 + i)",
                time: "10:00",
                duration: "00:30",
                phoneSystemId: "fernhill",
                phoneSystemName: "Fernhill IT",
                heard: true
            )
        }
        let snapshot = CarSnapshotItem(
            favourites: manyFavourites,
            recentCalls: manyCalls,
            voicemails: manyVoicemails,
            languageCode: "en",
            signedIn: true,
            locked: false,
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
        #expect((capped6?.templates[0] as? CPListTemplate)?.sections.first?.items.count == 6)
        #expect((capped6?.templates[1] as? CPListTemplate)?.sections.first?.items.count == 6)
        #expect((capped6?.templates[2] as? CPListTemplate)?.sections.first?.items.count == 6)

        // Hard cap stays at 12 on every tab even if a host reports 50.
        let cappedHard = CarPlayTemplateBuilder.buildRootTemplate(
            snapshot: snapshot,
            maxItems: 50,
            maxTabs: 3,
            onSelectCall: { _ in },
            onOpenContact: { _ in },
            onSelectVoicemail: { _ in }
        ) as? CPTabBarTemplate
        #expect((cappedHard?.templates[0] as? CPListTemplate)?.sections.first?.items.count == 12)
        #expect((cappedHard?.templates[1] as? CPListTemplate)?.sections.first?.items.count == 12)
        #expect((cappedHard?.templates[2] as? CPListTemplate)?.sections.first?.items.count == 12)

        let cappedTabs = CarPlayTemplateBuilder.buildRootTemplate(
            snapshot: snapshot,
            maxItems: 12,
            maxTabs: 2,
            onSelectCall: { _ in },
            onOpenContact: { _ in },
            onSelectVoicemail: { _ in }
        ) as? CPTabBarTemplate
        #expect(cappedTabs?.templates.count == 2)
    }

    @Test func siriIntentResolvesDisambiguatesBlocksWhenLockedAndDonates() async {
        let store = CarDataStore()
        let sink = RecordingSiriDonationSink()
        let handler = NeoPbxStartCallIntentHandler(store: store, donationSink: sink)

        let contacts = [
            CarFavouriteItem(
                id: "fav-lea",
                name: "Lea Brandt",
                number: "+49 30 23125 202",
                additionalNumbers: [],
                phoneSystemId: "fernhill",
                phoneSystemName: "Fernhill IT",
                subtitle: nil
            ),
            CarFavouriteItem(
                id: "fav-jonas-1",
                name: "Jonas Weber",
                number: "+49 30 23125 234",
                additionalNumbers: [],
                phoneSystemId: "fernhill",
                phoneSystemName: "Fernhill IT",
                subtitle: nil
            ),
            CarFavouriteItem(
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

        let spokenLea = INPerson(
            personHandle: INPersonHandle(value: "", type: .unknown),
            nameComponents: nil,
            displayName: "Lea",
            image: nil,
            contactIdentifier: nil,
            customIdentifier: nil
        )
        #expect(handler.resolveContactOutcome(for: spokenLea, in: contacts) == .resolved(contacts[0]))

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

        // Ambiguous first name resolves specifically to .disambiguation with both matching contacts.
        let spokenJonas = INPerson(
            personHandle: INPersonHandle(value: "", type: .unknown),
            nameComponents: nil,
            displayName: "Jonas",
            image: nil,
            contactIdentifier: nil,
            customIdentifier: nil
        )
        #expect(
            handler.resolveContactOutcome(for: spokenJonas, in: contacts)
                == .disambiguation([contacts[1], contacts[2]])
        )

        // App-locked snapshot blocks Siri automatic call queueing and requires app launch.
        store.updateSnapshot(makeSampleSnapshot(signedIn: true, locked: true))
        let lockedResponse = await withCheckedContinuation { continuation in
            handler.handle(intent: leaIntent) { result in
                continuation.resume(returning: result)
            }
        }
        #expect(lockedResponse.code == .failureRequiringAppLaunch)
        #expect(store.takePendingCallRequests().isEmpty)

        // Siri Info.plist flag gates donation checks.
        #expect(SystemSiriDonationSink.canDonateVocabulary(in: [:]) == false)
        #expect(SystemSiriDonationSink.canDonateInteractions(in: [:]) == false)
        let enabledInfo: [String: Any] = [
            SystemSiriDonationSink.siriEnabledFlagKey: true,
            "NSSiriUsageDescription": "Use Siri to start calls with NeoPBX.",
            "NSUserActivityTypes": ["INStartCallIntent"],
        ]
        #expect(SystemSiriDonationSink.canDonateVocabulary(in: enabledInfo) == true)
        #expect(SystemSiriDonationSink.canDonateInteractions(in: enabledInfo) == true)
    }
    #endif
}
