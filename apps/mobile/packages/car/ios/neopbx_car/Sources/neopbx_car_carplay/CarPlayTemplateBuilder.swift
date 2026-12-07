#if NEOPBX_CAR_SWIFTPM_SPLIT || NEOPBX_CARPLAY_ENABLED || NEOPBX_CARPLAY_POD
import CarPlay
import Foundation
import UIKit

#if NEOPBX_CAR_SWIFTPM_SPLIT || NEOPBX_CARPLAY_ENABLED
import neopbx_car
#endif

/// Builds CarPlay templates permitted for the Communication category:
/// `CPTabBarTemplate`, `CPListTemplate` and `CPContactTemplate`.
///
/// CarPlay provides no keypad template for third-party apps; drivers start
/// calls from Favourites, Recent calls, a contact screen or Siri.
enum CarPlayTemplateBuilder {
    static func buildRootTemplate(
        snapshot: CarSnapshotItem,
        maxItems: Int = CarPlayTemplateBuilder.defaultHostListLimit(),
        maxTabs: Int = CarPlayTemplateBuilder.defaultHostTabLimit(),
        onSelectCall: @escaping (CarCallRequestItem) -> Void,
        onOpenContact: @escaping (CarFavouriteItem) -> Void,
        onSelectVoicemail: @escaping (CarVoicemailRequestItem) -> Void
    ) -> CPTemplate {
        let strings = snapshot.strings
        if !snapshot.signedIn {
            let signedOut = CPListTemplate(title: strings.signInRequiredTitle, sections: [])
            signedOut.emptyViewTitleVariants = [strings.signInRequiredTitle]
            signedOut.emptyViewSubtitleVariants = [strings.signInRequiredBody]
            return signedOut
        }
        if snapshot.locked {
            let lockedList = CPListTemplate(title: strings.lockedTitle, sections: [])
            lockedList.emptyViewTitleVariants = [strings.lockedTitle]
            lockedList.emptyViewSubtitleVariants = [strings.lockedBody]
            return lockedList
        }

        let tabs = buildTabTemplates(
            snapshot: snapshot,
            maxItems: maxItems,
            maxTabs: maxTabs,
            onSelectCall: onSelectCall,
            onOpenContact: onOpenContact,
            onSelectVoicemail: onSelectVoicemail
        )
        return CPTabBarTemplate(templates: tabs)
    }

    static func buildTabTemplates(
        snapshot: CarSnapshotItem,
        maxItems: Int = CarPlayTemplateBuilder.defaultHostListLimit(),
        maxTabs: Int = CarPlayTemplateBuilder.defaultHostTabLimit(),
        onSelectCall: @escaping (CarCallRequestItem) -> Void,
        onOpenContact: @escaping (CarFavouriteItem) -> Void,
        onSelectVoicemail: @escaping (CarVoicemailRequestItem) -> Void
    ) -> [CPTemplate] {
        let strings = snapshot.strings
        let itemLimit = CarFormatting.clampListLimit(maxItems)
        let tabLimit = CarFormatting.clampTabCount(maxTabs)
        let showPhoneSystem = CarFormatting.hasMultiplePhoneSystems(snapshot)

        let favouritesTab = buildFavouritesTemplate(
            favourites: Array(snapshot.favourites.prefix(itemLimit)),
            strings: strings,
            showPhoneSystem: showPhoneSystem,
            onSelectCall: onSelectCall,
            onOpenContact: onOpenContact
        )

        let recentCallsTab = buildRecentCallsTemplate(
            calls: Array(snapshot.recentCalls.prefix(itemLimit)),
            strings: strings,
            showPhoneSystem: showPhoneSystem,
            onSelectCall: onSelectCall
        )

        let voicemailTab = buildVoicemailTemplate(
            voicemails: Array(snapshot.voicemails.prefix(itemLimit)),
            strings: strings,
            showPhoneSystem: showPhoneSystem,
            onSelectVoicemail: onSelectVoicemail
        )

        let allTabs: [CPTemplate] = [favouritesTab, recentCallsTab, voicemailTab]
        return Array(allTabs.prefix(tabLimit))
    }

    static func buildFavouritesTemplate(
        favourites: [CarFavouriteItem],
        strings: CarStringsItem,
        showPhoneSystem: Bool,
        onSelectCall: @escaping (CarCallRequestItem) -> Void,
        onOpenContact: @escaping (CarFavouriteItem) -> Void
    ) -> CPListTemplate {
        let items: [CPListItem] = favourites.map { favourite in
            let item = CPListItem(
                text: favourite.name,
                detailText: CarFormatting.favouriteSubtitle(
                    favourite,
                    showPhoneSystem: showPhoneSystem
                ),
                image: symbolImage("phone.fill")
            )
            item.handler = { _, completion in
                if favourite.additionalNumbers.isEmpty {
                    onSelectCall(
                        CarCallRequestItem(
                            number: favourite.number,
                            personName: favourite.name,
                            contactId: favourite.id,
                            phoneSystemId: favourite.phoneSystemId,
                            origin: .carPlay
                        )
                    )
                } else {
                    onOpenContact(favourite)
                }
                completion()
            }
            return item
        }

        let sections = items.isEmpty ? [] : [CPListSection(items: items)]
        let template = CPListTemplate(title: strings.favouritesTab, sections: sections)
        template.tabTitle = strings.favouritesTab
        template.tabImage = symbolImage("star.fill")
        template.emptyViewTitleVariants = [strings.emptyFavourites]
        return template
    }

    static func buildRecentCallsTemplate(
        calls: [CarRecentCallItem],
        strings: CarStringsItem,
        showPhoneSystem: Bool,
        onSelectCall: @escaping (CarCallRequestItem) -> Void
    ) -> CPListTemplate {
        let items: [CPListItem] = calls.map { call in
            let item = CPListItem(
                text: call.name,
                detailText: CarFormatting.recentCallSubtitle(
                    call,
                    strings: strings,
                    showPhoneSystem: showPhoneSystem
                ),
                image: symbolImage(iconName(for: call.direction))
            )
            item.handler = { _, completion in
                onSelectCall(
                    CarCallRequestItem(
                        number: call.number,
                        personName: call.name,
                        contactId: call.contactId,
                        phoneSystemId: call.phoneSystemId,
                        origin: .carPlay
                    )
                )
                completion()
            }
            return item
        }

        let sections = items.isEmpty ? [] : [CPListSection(items: items)]
        let template = CPListTemplate(title: strings.recentCallsTab, sections: sections)
        template.tabTitle = strings.recentCallsTab
        template.tabImage = symbolImage("clock.fill")
        template.emptyViewTitleVariants = [strings.emptyRecentCalls]
        return template
    }

    static func buildVoicemailTemplate(
        voicemails: [CarVoicemailItem],
        strings: CarStringsItem,
        showPhoneSystem: Bool,
        onSelectVoicemail: @escaping (CarVoicemailRequestItem) -> Void
    ) -> CPListTemplate {
        let items: [CPListItem] = voicemails.map { voicemail in
            let item = CPListItem(
                text: voicemail.name,
                detailText: CarFormatting.voicemailSubtitle(
                    voicemail,
                    strings: strings,
                    showPhoneSystem: showPhoneSystem
                ),
                image: symbolImage("play.fill")
            )
            item.handler = { _, completion in
                onSelectVoicemail(
                    CarVoicemailRequestItem(
                        voicemailId: voicemail.id,
                        phoneSystemId: voicemail.phoneSystemId,
                        origin: .carPlay
                    )
                )
                completion()
            }
            return item
        }

        let sections = items.isEmpty ? [] : [CPListSection(items: items)]
        let template = CPListTemplate(title: strings.voicemailTab, sections: sections)
        template.tabTitle = strings.voicemailTab
        template.tabImage = symbolImage("recordingtape")
        template.emptyViewTitleVariants = [strings.emptyVoicemail]
        return template
    }

    static func buildContactTemplate(
        favourite: CarFavouriteItem,
        strings: CarStringsItem,
        onSelectCall: @escaping (CarCallRequestItem) -> Void,
        onShowAllNumbers: @escaping (CarFavouriteItem) -> Void
    ) -> CPContactTemplate {
        let avatar = symbolImage("person.crop.circle.fill")
        let contact = CPContact(name: favourite.name, image: avatar)
        contact.subtitle = CarFormatting.joinAttributes([
            favourite.number,
            favourite.phoneSystemName,
        ])

        let allNumbers = CarFormatting.allNumbers(for: favourite, strings: strings)
        if allNumbers.count > 1 {
            let summary = allNumbers
                .map { CarFormatting.joinAttributes([$0.label, $0.number]) }
                .joined(separator: ", ")
            contact.informativeText = summary
        } else if let subtitle = favourite.subtitle, !subtitle.isEmpty {
            contact.informativeText = subtitle
        }

        var actions: [CPButton] = [
            CPContactCallButton { _ in
                onSelectCall(
                    CarCallRequestItem(
                        number: favourite.number,
                        personName: favourite.name,
                        contactId: favourite.id,
                        phoneSystemId: favourite.phoneSystemId,
                        origin: .carPlay
                    )
                )
            }
        ]

        if !favourite.additionalNumbers.isEmpty {
            let numbersButton = CPButton(image: symbolImage("list.bullet")) { _ in
                onShowAllNumbers(favourite)
            }
            actions.append(numbersButton)
        }

        contact.actions = Array(actions.prefix(CarFormatting.maxContactNumbers))
        return CPContactTemplate(contact: contact)
    }

    static func buildNumbersListTemplate(
        favourite: CarFavouriteItem,
        strings: CarStringsItem,
        onSelectCall: @escaping (CarCallRequestItem) -> Void
    ) -> CPListTemplate {
        let numbers = CarFormatting.allNumbers(for: favourite, strings: strings)
        let items: [CPListItem] = numbers.map { entry in
            let item = CPListItem(
                text: entry.number,
                detailText: CarFormatting.joinAttributes([
                    entry.label,
                    favourite.phoneSystemName,
                ]),
                image: symbolImage("phone.fill")
            )
            item.handler = { _, completion in
                onSelectCall(
                    CarCallRequestItem(
                        number: entry.number,
                        personName: favourite.name,
                        contactId: favourite.id,
                        phoneSystemId: favourite.phoneSystemId,
                        origin: .carPlay
                    )
                )
                completion()
            }
            return item
        }

        let section = CPListSection(
            items: items,
            header: strings.numbersSection,
            sectionIndexTitle: nil
        )
        return CPListTemplate(title: favourite.name, sections: [section])
    }

    static func defaultHostListLimit() -> Int {
        return CarFormatting.clampListLimit(CPListTemplate.maximumItemCount)
    }

    static func defaultHostTabLimit() -> Int {
        return CarFormatting.clampTabCount(CPTabBarTemplate.maximumTabCount)
    }

    private static func iconName(for direction: CarCallDirectionKind) -> String {
        switch direction {
        case .incoming:
            return "phone.arrow.down.left.fill"
        case .outgoing:
            return "phone.arrow.up.right.fill"
        case .missed:
            return "phone.down.fill"
        }
    }

    private static func symbolImage(_ name: String) -> UIImage {
        return UIImage(systemName: name) ?? UIImage()
    }
}
#endif
