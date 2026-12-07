#if NEOPBX_CAR_SWIFTPM_SPLIT || NEOPBX_CARPLAY_ENABLED || NEOPBX_CARPLAY_POD
import CarPlay
import Foundation

#if NEOPBX_CAR_SWIFTPM_SPLIT || NEOPBX_CARPLAY_ENABLED
import neopbx_car
#endif

/// Minimal abstraction over `CPInterfaceController` so scene attachment,
/// template stack depth and disabled-setting behaviour can be unit-tested
/// without a live CarPlay head unit.
protocol CarPlayInterfaceControlling: AnyObject {
    var templateDepth: Int { get }
    func setRoot(_ template: CPTemplate, animated: Bool)
    func push(_ template: CPTemplate, animated: Bool)
    func updateTabBar(_ tabBar: CPTabBarTemplate, templates: [CPTemplate])
}

final class LiveCarPlayInterfaceController: CarPlayInterfaceControlling {
    private let controller: CPInterfaceController

    init(_ controller: CPInterfaceController) {
        self.controller = controller
    }

    var templateDepth: Int {
        return controller.templates.count
    }

    func setRoot(_ template: CPTemplate, animated: Bool) {
        controller.setRootTemplate(template, animated: animated, completion: nil)
    }

    func push(_ template: CPTemplate, animated: Bool) {
        controller.pushTemplate(template, animated: animated, completion: nil)
    }

    func updateTabBar(_ tabBar: CPTabBarTemplate, templates: [CPTemplate]) {
        tabBar.updateTemplates(templates)
    }
}

/// Manages the CarPlay scene lifecycle and enforces `CarPlayConfiguration`.
///
/// Updates existing `CPTabBarTemplate` tabs in place via `updateTemplates` so
/// pushed contact screens and the driver's selected tab survive snapshot
/// refreshes, and forwards `CPSessionConfiguration` driving restrictions to
/// Dart via `CarDataStore`.
final class CarPlaySceneCoordinator {
    let configuration: CarPlayConfiguration
    private let store: CarDataStore
    private let maxItemsProvider: () -> Int
    private let maxTabsProvider: () -> Int

    private var interfaceController: CarPlayInterfaceControlling?
    private var activeTabBar: CPTabBarTemplate?
    private var listenerToken: UUID?

    private(set) var isSceneActive: Bool = false

    init(
        configuration: CarPlayConfiguration = CarPlayConfiguration.fromBundle(.main),
        store: CarDataStore = .shared,
        maxItemsProvider: @escaping () -> Int = { CarPlayTemplateBuilder.defaultHostListLimit() },
        maxTabsProvider: @escaping () -> Int = { CarPlayTemplateBuilder.defaultHostTabLimit() }
    ) {
        self.configuration = configuration
        self.store = store
        self.maxItemsProvider = maxItemsProvider
        self.maxTabsProvider = maxTabsProvider
    }

    @discardableResult
    func connect(
        interfaceController: CarPlayInterfaceControlling,
        initialDrivingRestricted: Bool = false
    ) -> CPTemplate? {
        guard configuration.isCarPlayEnabled else {
            isSceneActive = false
            return nil
        }

        self.interfaceController = interfaceController
        isSceneActive = true

        let listLimit = CarFormatting.clampListLimit(maxItemsProvider())
        let phoneLocked = store.currentDrivingState().phoneLocked
        store.updateDrivingState(
            CarDrivingStateItem(
                connected: true,
                platform: .carPlay,
                driving: initialDrivingRestricted,
                phoneLocked: phoneLocked,
                maxListItems: listLimit
            )
        )

        if let existing = listenerToken {
            store.removeListener(existing)
        }
        listenerToken = store.addListener { [weak self] in
            DispatchQueue.main.async {
                self?.refreshRootTemplate()
            }
        }

        let root = buildCurrentRootTemplate()
        activeTabBar = root as? CPTabBarTemplate
        interfaceController.setRoot(root, animated: false)
        return root
    }

    func updateDrivingRestriction(_ isRestricted: Bool) {
        guard isSceneActive else {
            return
        }
        let current = store.currentDrivingState()
        let listLimit = CarFormatting.clampListLimit(maxItemsProvider())
        store.updateDrivingState(
            CarDrivingStateItem(
                connected: true,
                platform: .carPlay,
                driving: isRestricted,
                phoneLocked: current.phoneLocked,
                maxListItems: listLimit
            )
        )
    }

    func disconnect() {
        if let token = listenerToken {
            store.removeListener(token)
            listenerToken = nil
        }
        interfaceController = nil
        activeTabBar = nil
        if isSceneActive {
            isSceneActive = false
            let phoneLocked = store.currentDrivingState().phoneLocked
            store.updateDrivingState(
                CarDrivingStateItem(
                    connected: false,
                    platform: .none,
                    driving: false,
                    phoneLocked: phoneLocked,
                    maxListItems: CarDataStore.defaultMaxListItems
                )
            )
        }
    }

    func refreshRootTemplate() {
        guard isSceneActive, let controller = interfaceController else {
            return
        }
        let snapshot = store.currentSnapshot()
        if snapshot.signedIn && !snapshot.locked, let tabBar = activeTabBar {
            let tabs = buildCurrentTabTemplates(for: snapshot)
            controller.updateTabBar(tabBar, templates: tabs)
            return
        }

        let root = buildCurrentRootTemplate(for: snapshot)
        activeTabBar = root as? CPTabBarTemplate
        controller.setRoot(root, animated: false)
    }

    func openContact(_ favourite: CarFavouriteItem) {
        guard
            isSceneActive,
            let controller = interfaceController,
            controller.templateDepth < CarFormatting.maxTemplateDepth
        else {
            return
        }

        let strings = store.currentStrings()
        let contactTemplate = CarPlayTemplateBuilder.buildContactTemplate(
            favourite: favourite,
            strings: strings,
            onSelectCall: { [weak self] request in
                self?.store.enqueueOrDispatchCall(request)
            },
            onShowAllNumbers: { [weak self] person in
                self?.openNumbersList(for: person)
            }
        )
        controller.push(contactTemplate, animated: true)
    }

    func openNumbersList(for favourite: CarFavouriteItem) {
        guard
            isSceneActive,
            let controller = interfaceController,
            controller.templateDepth < CarFormatting.maxTemplateDepth
        else {
            return
        }

        let listTemplate = CarPlayTemplateBuilder.buildNumbersListTemplate(
            favourite: favourite,
            strings: store.currentStrings(),
            onSelectCall: { [weak self] request in
                self?.store.enqueueOrDispatchCall(request)
            }
        )
        controller.push(listTemplate, animated: true)
    }

    private func buildCurrentRootTemplate(for snapshot: CarSnapshotItem? = nil) -> CPTemplate {
        let activeSnapshot = snapshot ?? store.currentSnapshot()
        return CarPlayTemplateBuilder.buildRootTemplate(
            snapshot: activeSnapshot,
            maxItems: maxItemsProvider(),
            maxTabs: maxTabsProvider(),
            onSelectCall: { [weak self] request in
                self?.store.enqueueOrDispatchCall(request)
            },
            onOpenContact: { [weak self] favourite in
                self?.openContact(favourite)
            },
            onSelectVoicemail: { [weak self] request in
                self?.store.enqueueOrDispatchVoicemail(request)
            }
        )
    }

    private func buildCurrentTabTemplates(for snapshot: CarSnapshotItem) -> [CPTemplate] {
        return CarPlayTemplateBuilder.buildTabTemplates(
            snapshot: snapshot,
            maxItems: maxItemsProvider(),
            maxTabs: maxTabsProvider(),
            onSelectCall: { [weak self] request in
                self?.store.enqueueOrDispatchCall(request)
            },
            onOpenContact: { [weak self] favourite in
                self?.openContact(favourite)
            },
            onSelectVoicemail: { [weak self] request in
                self?.store.enqueueOrDispatchVoicemail(request)
            }
        )
    }
}
#endif
