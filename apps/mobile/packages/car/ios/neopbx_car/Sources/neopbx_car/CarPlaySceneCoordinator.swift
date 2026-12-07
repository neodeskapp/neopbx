import Foundation

#if canImport(CarPlay)
import CarPlay

/// Minimal abstraction over `CPInterfaceController` so scene attachment,
/// template stack depth and disabled-setting behaviour can be unit-tested
/// without a live CarPlay head unit.
protocol CarPlayInterfaceControlling: AnyObject {
    var templateDepth: Int { get }
    func setRoot(_ template: CPTemplate, animated: Bool)
    func push(_ template: CPTemplate, animated: Bool)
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
}

/// Manages the CarPlay scene lifecycle and enforces `CarPlayConfiguration`.
///
/// When `configuration.isCarPlayEnabled` is false (the default build), calling
/// `connect` does nothing and leaves no scene attached.
final class CarPlaySceneCoordinator {
    let configuration: CarPlayConfiguration
    private let store: CarDataStore
    private let maxItemsProvider: () -> Int
    private let maxTabsProvider: () -> Int

    private var interfaceController: CarPlayInterfaceControlling?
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
    func connect(interfaceController: CarPlayInterfaceControlling) -> CPTemplate? {
        guard configuration.isCarPlayEnabled else {
            isSceneActive = false
            return nil
        }

        self.interfaceController = interfaceController
        isSceneActive = true

        let listLimit = CarFormatting.clampListLimit(maxItemsProvider())
        store.updateDrivingState(
            WireDrivingState(
                connected: true,
                platform: .carPlay,
                driving: false,
                maxListItems: Int64(listLimit)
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
        interfaceController.setRoot(root, animated: false)
        return root
    }

    func disconnect() {
        if let token = listenerToken {
            store.removeListener(token)
            listenerToken = nil
        }
        interfaceController = nil
        if isSceneActive {
            isSceneActive = false
            store.updateDrivingState(
                WireDrivingState(
                    connected: false,
                    platform: .none,
                    driving: false,
                    maxListItems: Int64(CarDataStore.defaultMaxListItems)
                )
            )
        }
    }

    func refreshRootTemplate() {
        guard isSceneActive, let controller = interfaceController else {
            return
        }
        let root = buildCurrentRootTemplate()
        controller.setRoot(root, animated: false)
    }

    func openContact(_ favourite: WireFavourite) {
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

    func openNumbersList(for favourite: WireFavourite) {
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

    private func buildCurrentRootTemplate() -> CPTemplate {
        return CarPlayTemplateBuilder.buildRootTemplate(
            snapshot: store.currentSnapshot(),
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
