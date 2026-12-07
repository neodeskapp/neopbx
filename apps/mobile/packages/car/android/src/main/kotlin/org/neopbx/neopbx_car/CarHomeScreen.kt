package org.neopbx.neopbx_car

import androidx.car.app.CarContext
import androidx.car.app.Screen
import androidx.car.app.constraints.ConstraintManager
import androidx.car.app.model.Action
import androidx.car.app.model.CarIcon
import androidx.car.app.model.Header
import androidx.car.app.model.ItemList
import androidx.car.app.model.ListTemplate
import androidx.car.app.model.MessageTemplate
import androidx.car.app.model.Row
import androidx.car.app.model.Tab
import androidx.car.app.model.TabContents
import androidx.car.app.model.TabTemplate
import androidx.car.app.model.Template
import androidx.core.graphics.drawable.IconCompat
import androidx.lifecycle.DefaultLifecycleObserver
import androidx.lifecycle.LifecycleOwner

/**
 * Root Android Auto screen for the `androidx.car.app.category.CALLING`
 * category.
 *
 * Shows Favourites, Recent calls and Voicemail inside a [TabTemplate] on
 * Car App API level 6+ hosts, or a plain [ListTemplate] fallback on older
 * hosts. Respects [ConstraintManager.CONTENT_LIMIT_TYPE_LIST] and never shows
 * a free-text input or keypad.
 */
class CarHomeScreen(
    carContext: CarContext,
    private val store: CarDataStore = CarDataStore.shared,
    private val hostListLimitProvider: (() -> Int)? = null,
) : Screen(carContext) {

    companion object {
        const val TAB_FAVOURITES = "favourites"
        const val TAB_RECENT_CALLS = "recent_calls"
        const val TAB_VOICEMAIL = "voicemail"
    }

    var activeTabId: String = TAB_FAVOURITES
        private set

    private val storeListener: () -> Unit = { invalidate() }

    init {
        lifecycle.addObserver(
            object : DefaultLifecycleObserver {
                override fun onCreate(owner: LifecycleOwner) {
                    store.addListener(storeListener)
                }

                override fun onDestroy(owner: LifecycleOwner) {
                    store.removeListener(storeListener)
                }
            },
        )
    }

    fun selectTab(tabId: String) {
        if (tabId == TAB_FAVOURITES || tabId == TAB_RECENT_CALLS || tabId == TAB_VOICEMAIL) {
            if (activeTabId != tabId) {
                activeTabId = tabId
                invalidate()
            }
        }
    }

    fun resolveHostListLimit(): Int {
        val rawHostLimit = hostListLimitProvider?.invoke()
            ?: if (carContext.carAppApiLevel >= 2) {
                runCatching {
                    val manager = carContext.getCarService(ConstraintManager::class.java)
                    manager.getContentLimit(ConstraintManager.CONTENT_LIMIT_TYPE_LIST)
                }.getOrDefault(CarDataStore.DEFAULT_MAX_LIST_ITEMS)
            } else {
                CarDataStore.DEFAULT_MAX_LIST_ITEMS
            }
        return CarFormatting.clampListLimit(rawHostLimit)
    }

    override fun onGetTemplate(): Template {
        val snapshot = store.currentSnapshot()
        val strings = snapshot.strings

        if (!CarFormatting.isUserUnlocked(carContext) || snapshot.locked) {
            return MessageTemplate.Builder(strings.lockedBody)
                .setHeader(
                    Header.Builder()
                        .setTitle(strings.lockedTitle)
                        .setStartHeaderAction(Action.APP_ICON)
                        .build(),
                )
                .build()
        }

        if (!snapshot.signedIn) {
            return MessageTemplate.Builder(strings.signInRequiredBody)
                .setHeader(
                    Header.Builder()
                        .setTitle(strings.signInRequiredTitle)
                        .setStartHeaderAction(Action.APP_ICON)
                        .build(),
                )
                .build()
        }

        val itemLimit = resolveHostListLimit()
        val showPhoneSystem = CarFormatting.hasMultiplePhoneSystems(snapshot)
        val activeList = buildTabListTemplate(
            tabId = activeTabId,
            snapshot = snapshot,
            itemLimit = itemLimit,
            showPhoneSystem = showPhoneSystem,
            includeHeader = carContext.carAppApiLevel < 6,
        )

        if (carContext.carAppApiLevel < 6) {
            return activeList
        }

        val tabCallback = object : TabTemplate.TabCallback {
            override fun onTabSelected(tabContentId: String) {
                selectTab(tabContentId)
            }
        }

        return TabTemplate.Builder(tabCallback)
            .setHeaderAction(Action.APP_ICON)
            .addTab(
                Tab.Builder()
                    .setTitle(strings.favouritesTab)
                    .setIcon(carIcon(R.drawable.ic_neopbx_car_favourites))
                    .setContentId(TAB_FAVOURITES)
                    .build(),
            )
            .addTab(
                Tab.Builder()
                    .setTitle(strings.recentCallsTab)
                    .setIcon(carIcon(R.drawable.ic_neopbx_car_recent))
                    .setContentId(TAB_RECENT_CALLS)
                    .build(),
            )
            .addTab(
                Tab.Builder()
                    .setTitle(strings.voicemailTab)
                    .setIcon(carIcon(R.drawable.ic_neopbx_car_voicemail))
                    .setContentId(TAB_VOICEMAIL)
                    .build(),
            )
            .setActiveTabContentId(activeTabId)
            .setTabContents(TabContents.Builder(activeList).build())
            .build()
    }

    private fun buildTabListTemplate(
        tabId: String,
        snapshot: WireCarSnapshot,
        itemLimit: Int,
        showPhoneSystem: Boolean,
        includeHeader: Boolean,
    ): ListTemplate {
        val strings = snapshot.strings
        val (title, itemList) = when (tabId) {
            TAB_RECENT_CALLS -> strings.recentCallsTab to buildRecentCallsList(
                calls = snapshot.recentCalls.take(itemLimit),
                strings = strings,
                showPhoneSystem = showPhoneSystem,
            )
            TAB_VOICEMAIL -> strings.voicemailTab to buildVoicemailList(
                voicemails = snapshot.voicemails.take(itemLimit),
                strings = strings,
                showPhoneSystem = showPhoneSystem,
            )
            else -> strings.favouritesTab to buildFavouritesList(
                favourites = snapshot.favourites.take(itemLimit),
                strings = strings,
                showPhoneSystem = showPhoneSystem,
            )
        }

        val builder = ListTemplate.Builder().setSingleList(itemList)
        if (includeHeader) {
            builder.setHeader(
                Header.Builder()
                    .setTitle(title)
                    .setStartHeaderAction(Action.APP_ICON)
                    .build(),
            )
        }
        return builder.build()
    }

    private fun buildFavouritesList(
        favourites: List<WireFavourite>,
        strings: WireCarStrings,
        showPhoneSystem: Boolean,
    ): ItemList {
        val builder = ItemList.Builder()
            .setNoItemsMessage(strings.emptyFavourites)
        val callIcon = carIcon(R.drawable.ic_neopbx_car_call)

        for (favourite in favourites) {
            val rowBuilder = Row.Builder()
                .setTitle(favourite.name)
                .setImage(callIcon)
                .addText(CarFormatting.favouriteSubtitle(favourite, showPhoneSystem))
                .setOnClickListener {
                    if (favourite.additionalNumbers.isEmpty()) {
                        store.enqueueOrDispatchCall(
                            WireCallRequest(
                                number = favourite.number,
                                personName = favourite.name,
                                contactId = favourite.id,
                                phoneSystemId = favourite.phoneSystemId,
                                origin = WireCarOrigin.ANDROID_AUTO,
                            ),
                        )
                    } else {
                        screenManager.push(
                                CarContactScreen(
                                    carContext = carContext,
                                    favourite = favourite,
                                    strings = strings,
                                    store = store,
                                ),
                        )
                    }
                }
            if (favourite.additionalNumbers.isNotEmpty()) {
                rowBuilder.setBrowsable(true)
            }
            builder.addItem(rowBuilder.build())
        }
        return builder.build()
    }

    private fun buildRecentCallsList(
        calls: List<WireRecentCall>,
        strings: WireCarStrings,
        showPhoneSystem: Boolean,
    ): ItemList {
        val builder = ItemList.Builder()
            .setNoItemsMessage(strings.emptyRecentCalls)
        val callIcon = carIcon(R.drawable.ic_neopbx_car_call)

        for (call in calls) {
            val row = Row.Builder()
                .setTitle(call.name)
                .setImage(callIcon)
                .addText(CarFormatting.recentCallSubtitle(call, strings, showPhoneSystem))
                .setOnClickListener {
                    store.enqueueOrDispatchCall(
                        WireCallRequest(
                            number = call.number,
                            personName = call.name,
                            contactId = call.contactId,
                            phoneSystemId = call.phoneSystemId,
                            origin = WireCarOrigin.ANDROID_AUTO,
                        ),
                    )
                }
                .build()
            builder.addItem(row)
        }
        return builder.build()
    }

    private fun buildVoicemailList(
        voicemails: List<WireVoicemail>,
        strings: WireCarStrings,
        showPhoneSystem: Boolean,
    ): ItemList {
        val builder = ItemList.Builder()
            .setNoItemsMessage(strings.emptyVoicemail)
        val playIcon = carIcon(R.drawable.ic_neopbx_car_play)

        for (voicemail in voicemails) {
            val row = Row.Builder()
                .setTitle(voicemail.name)
                .setImage(playIcon)
                .addText(CarFormatting.voicemailSubtitle(voicemail, strings, showPhoneSystem))
                .setOnClickListener {
                    store.enqueueOrDispatchVoicemail(
                        WireVoicemailRequest(
                            voicemailId = voicemail.id,
                            phoneSystemId = voicemail.phoneSystemId,
                            origin = WireCarOrigin.ANDROID_AUTO,
                        ),
                    )
                }
                .build()
            builder.addItem(row)
        }
        return builder.build()
    }

    private fun carIcon(drawableRes: Int): CarIcon {
        return CarIcon.Builder(
            IconCompat.createWithResource(carContext, drawableRes),
        ).build()
    }
}
