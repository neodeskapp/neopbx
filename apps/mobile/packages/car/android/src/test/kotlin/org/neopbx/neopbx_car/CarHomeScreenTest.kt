package org.neopbx.neopbx_car

import android.content.Intent
import androidx.car.app.HandshakeInfo
import androidx.car.app.OnDoneCallback
import androidx.car.app.model.ListTemplate
import androidx.car.app.model.MessageTemplate
import androidx.car.app.model.PaneTemplate
import androidx.car.app.model.Row
import androidx.car.app.model.TabTemplate
import androidx.car.app.testing.ScreenController
import androidx.car.app.testing.SessionController
import androidx.car.app.testing.TestCarContext
import androidx.lifecycle.Lifecycle
import androidx.test.core.app.ApplicationProvider
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class CarHomeScreenTest {
    private lateinit var store: CarDataStore
    private lateinit var carContext: TestCarContext

    private val noopDone = object : OnDoneCallback {}

    @Before
    fun setUp() {
        store = CarDataStore()
        carContext = TestCarContext.createCarContext(
            ApplicationProvider.getApplicationContext(),
        )
        carContext.updateHandshakeInfo(
            HandshakeInfo("org.neopbx.test.host", 6),
        )
    }

    @After
    fun tearDown() {
        store.resetForTesting()
    }

    private fun sampleSnapshot(
        languageCode: String = "en",
        strings: WireCarStrings = CarDataStore.defaultEnglishStrings(),
        signedIn: Boolean = true,
        locked: Boolean = false,
        extraPhoneSystem: Boolean = false,
    ): WireCarSnapshot {
        val secondSystemId = if (extraPhoneSystem) "branch-hamburg" else "fernhill"
        val secondSystemName = if (extraPhoneSystem) "Hamburg office" else "Fernhill IT"

        return WireCarSnapshot(
            favourites = listOf(
                WireFavourite(
                    id = "fav-lea",
                    name = "Lea Brandt",
                    number = "+49 30 23125 202",
                    additionalNumbers = emptyList(),
                    phoneSystemId = "fernhill",
                    phoneSystemName = "Fernhill IT",
                    subtitle = null,
                ),
                WireFavourite(
                    id = "fav-ben",
                    name = "Ben Schulz",
                    number = "+49 30 23125 203",
                    additionalNumbers = listOf(
                        WirePhoneNumber(label = "Mobile", number = "+49 30 23125 503"),
                    ),
                    phoneSystemId = secondSystemId,
                    phoneSystemName = secondSystemName,
                    subtitle = "Support",
                ),
                WireFavourite(
                    id = "fav-klara",
                    name = "Klara Hoffmann",
                    number = "+49 30 23125 204",
                    additionalNumbers = listOf(
                        WirePhoneNumber(label = "Extension", number = "204"),
                        WirePhoneNumber(label = "Mobile", number = "+49 30 23125 504"),
                    ),
                    phoneSystemId = "fernhill",
                    phoneSystemName = "Fernhill IT",
                    subtitle = null,
                ),
            ),
            recentCalls = listOf(
                WireRecentCall(
                    id = "rc-1",
                    name = "Jonas Weber",
                    number = "030 23125 234",
                    time = "09:42",
                    duration = null,
                    direction = WireCallDirection.MISSED,
                    phoneSystemId = "fernhill",
                    phoneSystemName = "Fernhill IT",
                    contactId = "contact-jonas",
                    additionalNumbers = emptyList(),
                ),
            ),
            voicemails = listOf(
                WireVoicemail(
                    id = "vm-1",
                    name = "Klara Hoffmann",
                    number = "+49 30 23125 417",
                    time = "08:15",
                    duration = "00:48",
                    phoneSystemId = "fernhill",
                    phoneSystemName = "Fernhill IT",
                    heard = false,
                ),
            ),
            languageCode = languageCode,
            signedIn = signedIn,
            locked = locked,
            strings = strings,
        )
    }

    @Test
    fun signedOutShowsMessageTemplate() {
        store.updateSnapshot(sampleSnapshot(signedIn = false))
        val screen = CarHomeScreen(carContext, store)
        val controller = ScreenController(screen)
        controller.moveToState(Lifecycle.State.RESUMED)

        val template = screen.onGetTemplate()
        assertTrue(template is MessageTemplate)
        val message = template as MessageTemplate
        assertEquals(
            "Open NeoPBX on your phone to sign in.",
            message.message.toString(),
        )
    }

    @Test
    fun lockedSnapshotShowsLockedMessageTemplateAndHidesAllLists() {
        store.updateSnapshot(sampleSnapshot(locked = true))
        val screen = CarHomeScreen(carContext, store)
        val controller = ScreenController(screen)
        controller.moveToState(Lifecycle.State.RESUMED)

        val template = screen.onGetTemplate()
        assertTrue(template is MessageTemplate)
        val message = template as MessageTemplate
        assertEquals("NeoPBX is locked", message.header?.title.toString())
        assertEquals(
            "Open NeoPBX on your phone when parked to unlock.",
            message.message.toString(),
        )
    }

    @Test
    fun emptyListsShowPlainEmptyMessagesOnAllThreeTabs() {
        store.updateSnapshot(
            sampleSnapshot().copy(
                favourites = emptyList(),
                recentCalls = emptyList(),
                voicemails = emptyList(),
            ),
        )
        val screen = CarHomeScreen(carContext, store)
        val controller = ScreenController(screen)
        controller.moveToState(Lifecycle.State.RESUMED)

        val favTab = screen.onGetTemplate() as TabTemplate
        val favList = (favTab.tabContents.template as ListTemplate).singleList!!
        assertEquals(0, favList.items.size)
        assertEquals("No favourites", favList.noItemsMessage.toString())

        screen.selectTab(CarHomeScreen.TAB_RECENT_CALLS)
        val recentTab = screen.onGetTemplate() as TabTemplate
        val recentList = (recentTab.tabContents.template as ListTemplate).singleList!!
        assertEquals(0, recentList.items.size)
        assertEquals("No recent calls", recentList.noItemsMessage.toString())

        screen.selectTab(CarHomeScreen.TAB_VOICEMAIL)
        val vmTab = screen.onGetTemplate() as TabTemplate
        val vmList = (vmTab.tabContents.template as ListTemplate).singleList!!
        assertEquals(0, vmList.items.size)
        assertEquals("No voicemail", vmList.noItemsMessage.toString())
    }

    @Test
    fun signedInBuildsThreeTabsAndDispatchesFavouriteCall() {
        store.updateSnapshot(sampleSnapshot())
        val screen = CarHomeScreen(carContext, store)
        val controller = ScreenController(screen)
        controller.moveToState(Lifecycle.State.RESUMED)

        val tabTemplate = screen.onGetTemplate() as TabTemplate
        assertEquals(3, tabTemplate.tabs.size)
        assertEquals("Favourites", tabTemplate.tabs[0].title.toString())
        assertEquals("Recent calls", tabTemplate.tabs[1].title.toString())
        assertEquals("Voicemail", tabTemplate.tabs[2].title.toString())

        val listTemplate = tabTemplate.tabContents.template as ListTemplate
        val items = listTemplate.singleList!!.items
        assertEquals(3, items.size)

        val leaRow = items[0] as Row
        assertEquals("Lea Brandt", leaRow.title.toString())
        assertEquals("+49 30 23125 202", leaRow.texts[0].toString())
        assertFalse(leaRow.texts[0].toString().contains("·"))

        // Tapping single-number favourite dispatches a call directly.
        leaRow.onClickDelegate!!.sendClick(noopDone)
        val calls = store.takePendingCallRequests()
        assertEquals(1, calls.size)
        assertEquals("+49 30 23125 202", calls[0].number)
        assertEquals("Lea Brandt", calls[0].personName)
        assertEquals("fernhill", calls[0].phoneSystemId)
        assertEquals(WireCarOrigin.ANDROID_AUTO, calls[0].origin)
    }

    @Test
    fun multiNumberFavouritePushesContactScreenAndDialsSelectedNumber() {
        store.updateSnapshot(sampleSnapshot())
        val screen = CarHomeScreen(carContext, store)
        val controller = ScreenController(screen)
        controller.moveToState(Lifecycle.State.RESUMED)

        val tabTemplate = screen.onGetTemplate() as TabTemplate
        val listTemplate = tabTemplate.tabContents.template as ListTemplate

        // Ben has 2 numbers -> pushes CarContactScreen showing PaneTemplate with 2 call actions.
        val benRow = listTemplate.singleList!!.items[1] as Row
        benRow.onClickDelegate!!.sendClick(noopDone)

        val pushed = screen.screenManager.top
        assertTrue(pushed is CarContactScreen)
        val contactTemplate = pushed.onGetTemplate() as PaneTemplate
        val actions = contactTemplate.pane.actions
        assertEquals(2, actions.size)
        actions[1].onClickDelegate!!.sendClick(noopDone)

        val calls = store.takePendingCallRequests()
        assertEquals(1, calls.size)
        assertEquals("+49 30 23125 503", calls[0].number)
        assertEquals("fav-ben", calls[0].contactId)

        // Klara has 3 numbers -> CarContactScreen renders ListTemplate of all 3 numbers.
        val klaraRow = listTemplate.singleList!!.items[2] as Row
        klaraRow.onClickDelegate!!.sendClick(noopDone)
        val klaraScreen = screen.screenManager.top as CarContactScreen
        val klaraList = klaraScreen.onGetTemplate() as ListTemplate
        assertEquals(3, klaraList.singleList!!.items.size)
        val extRow = klaraList.singleList!!.items[1] as Row
        assertEquals("204", extRow.title.toString())
        extRow.onClickDelegate!!.sendClick(noopDone)
        assertEquals("204", store.takePendingCallRequests().single().number)

        // PaneTemplate respects CONTENT_LIMIT_TYPE_PANE row cap and contact screen caps numbers at 4.
        val tightPaneScreen = CarContactScreen(
            carContext = carContext,
            favourite = sampleSnapshot().favourites[1],
            strings = CarDataStore.defaultEnglishStrings(),
            store = store,
            hostPaneLimitProvider = { 2 },
        )
        val tightPane = tightPaneScreen.onGetTemplate() as PaneTemplate
        assertEquals(2, tightPane.pane.rows.size)
        assertEquals(2, tightPane.pane.actions.size)

        val sixNumberContact = WireFavourite(
            id = "fav-many",
            name = "Mira Lindner",
            number = "+49 30 23125 210",
            additionalNumbers = (1..5).map { idx ->
                WirePhoneNumber(label = "Line $idx", number = "+49 30 23125 ${210 + idx}")
            },
            phoneSystemId = "fernhill",
            phoneSystemName = "Fernhill IT",
            subtitle = null,
        )
        val cappedNumbersScreen = CarContactScreen(
            carContext = carContext,
            favourite = sixNumberContact,
            strings = CarDataStore.defaultEnglishStrings(),
            store = store,
        )
        val cappedNumbersList = cappedNumbersScreen.onGetTemplate() as ListTemplate
        assertEquals(4, cappedNumbersList.singleList!!.items.size)
    }

    @Test
    fun recentCallsAndVoicemailTabsRenderAndDispatchIntents() {
        store.updateSnapshot(sampleSnapshot(extraPhoneSystem = true))
        val screen = CarHomeScreen(carContext, store)
        val controller = ScreenController(screen)
        controller.moveToState(Lifecycle.State.RESUMED)

        // Switch to Recent calls tab.
        screen.selectTab(CarHomeScreen.TAB_RECENT_CALLS)
        val recentTab = screen.onGetTemplate() as TabTemplate
        val recentList = recentTab.tabContents.template as ListTemplate
        val callRow = recentList.singleList!!.items.single() as Row
        assertEquals("Jonas Weber", callRow.title.toString())
        assertEquals("Missed, 030 23125 234, 09:42, Fernhill IT", callRow.texts[0].toString())

        callRow.onClickDelegate!!.sendClick(noopDone)
        val callReq = store.takePendingCallRequests().single()
        assertEquals("030 23125 234", callReq.number)
        assertEquals("fernhill", callReq.phoneSystemId)

        // Switch to Voicemail tab.
        screen.selectTab(CarHomeScreen.TAB_VOICEMAIL)
        val vmTab = screen.onGetTemplate() as TabTemplate
        val vmList = vmTab.tabContents.template as ListTemplate
        val vmRow = vmList.singleList!!.items.single() as Row
        assertEquals("Klara Hoffmann", vmRow.title.toString())
        assertEquals("New, 08:15, 00:48, Fernhill IT", vmRow.texts[0].toString())

        vmRow.onClickDelegate!!.sendClick(noopDone)
        val vmReq = store.takePendingVoicemailRequests().single()
        assertEquals("vm-1", vmReq.voicemailId)
        assertEquals("fernhill", vmReq.phoneSystemId)
        assertEquals(WireCarOrigin.ANDROID_AUTO, vmReq.origin)
    }

    @Test
    fun enforcesConstraintManagerAndHardMaxListLimits() {
        val manyFavourites = (1..20).map { i ->
            WireFavourite(
                id = "fav-$i",
                name = "Colleague $i",
                number = "+49 30 23125 ${100 + i}",
                additionalNumbers = emptyList(),
                phoneSystemId = "fernhill",
                phoneSystemName = "Fernhill IT",
                subtitle = null,
            )
        }
        val manyCalls = (1..20).map { i ->
            WireRecentCall(
                id = "rc-$i",
                name = "Caller $i",
                number = "030 23125 ${300 + i}",
                time = "09:10",
                duration = null,
                direction = WireCallDirection.INCOMING,
                phoneSystemId = "fernhill",
                phoneSystemName = "Fernhill IT",
                contactId = null,
                additionalNumbers = emptyList(),
            )
        }
        val manyVoicemails = (1..20).map { i ->
            WireVoicemail(
                id = "vm-$i",
                name = "Sender $i",
                number = "+49 30 23125 ${400 + i}",
                time = "10:00",
                duration = "00:30",
                phoneSystemId = "fernhill",
                phoneSystemName = "Fernhill IT",
                heard = true,
            )
        }
        store.updateSnapshot(
            sampleSnapshot().copy(
                favourites = manyFavourites,
                recentCalls = manyCalls,
                voicemails = manyVoicemails,
            ),
        )

        // Default TestCarContext ConstraintManager caps list items to 6 on every tab.
        val defaultScreen = CarHomeScreen(carContext, store)
        val defaultTab = defaultScreen.onGetTemplate() as TabTemplate
        val defaultList = defaultTab.tabContents.template as ListTemplate
        assertEquals(6, defaultList.singleList!!.items.size)

        defaultScreen.selectTab(CarHomeScreen.TAB_RECENT_CALLS)
        val recentList6 = ((defaultScreen.onGetTemplate() as TabTemplate).tabContents.template as ListTemplate)
        assertEquals(6, recentList6.singleList!!.items.size)

        defaultScreen.selectTab(CarHomeScreen.TAB_VOICEMAIL)
        val vmList6 = ((defaultScreen.onGetTemplate() as TabTemplate).tabContents.template as ListTemplate)
        assertEquals(6, vmList6.singleList!!.items.size)

        // Even if a host reports 30 items allowed, NeoPBX clamps all three tabs to 12.
        val wideScreen = CarHomeScreen(carContext, store, hostListLimitProvider = { 30 })
        val wideTab = wideScreen.onGetTemplate() as TabTemplate
        val wideList = wideTab.tabContents.template as ListTemplate
        assertEquals(12, wideList.singleList!!.items.size)

        wideScreen.selectTab(CarHomeScreen.TAB_RECENT_CALLS)
        val wideRecent = ((wideScreen.onGetTemplate() as TabTemplate).tabContents.template as ListTemplate)
        assertEquals(12, wideRecent.singleList!!.items.size)

        wideScreen.selectTab(CarHomeScreen.TAB_VOICEMAIL)
        val wideVm = ((wideScreen.onGetTemplate() as TabTemplate).tabContents.template as ListTemplate)
        assertEquals(12, wideVm.singleList!!.items.size)
    }

    @Test
    fun fallsBackToListTemplateOnOlderCarApiLevels() {
        carContext.updateHandshakeInfo(
            HandshakeInfo("org.neopbx.test.host", 5),
        )
        store.updateSnapshot(sampleSnapshot())
        val screen = CarHomeScreen(carContext, store)

        val template = screen.onGetTemplate()
        assertTrue(template is ListTemplate)
    }

    @Test
    fun sessionReportsConnectionAndHandlesVoiceIntent() {
        store.updateSnapshot(sampleSnapshot())
        val session = NeoPbxCarSession(store)
        val launchIntent = Intent(Intent.ACTION_VIEW, android.net.Uri.parse("neopbx://call?name=Lea"))
        val sessionController = SessionController(session, carContext, launchIntent)

        sessionController.moveToState(Lifecycle.State.RESUMED)
        assertTrue(store.currentDrivingState().connected)
        assertEquals(WireCarPlatform.ANDROID_AUTO, store.currentDrivingState().platform)

        val calls = store.takePendingCallRequests()
        assertEquals(1, calls.size)
        assertEquals("Lea Brandt", calls[0].personName)
        assertEquals("+49 30 23125 202", calls[0].number)
        assertEquals(WireCarOrigin.GOOGLE_ASSISTANT, calls[0].origin)

        sessionController.moveToState(Lifecycle.State.DESTROYED)
        assertFalse(store.currentDrivingState().connected)
    }
}
