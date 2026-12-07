package org.neopbx.neopbx_car

import android.content.Intent
import android.net.Uri
import androidx.test.core.app.ApplicationProvider
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class CarVoiceAndPluginTest {
    private val contacts = listOf(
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
            id = "fav-jonas-1",
            name = "Jonas Weber",
            number = "+49 30 23125 234",
            additionalNumbers = emptyList(),
            phoneSystemId = "fernhill",
            phoneSystemName = "Fernhill IT",
            subtitle = null,
        ),
        WireFavourite(
            id = "fav-jonas-2",
            name = "Jonas Klein",
            number = "+49 30 23125 235",
            additionalNumbers = emptyList(),
            phoneSystemId = "fernhill",
            phoneSystemName = "Fernhill IT",
            subtitle = null,
        ),
    )

    @Test
    fun parsesDeepLinkAndResolvesUniqueFirstName() {
        val intent = Intent(Intent.ACTION_VIEW, Uri.parse("neopbx://call?name=Lea"))
        val request = CarVoiceIntentParser.parse(intent, contacts)

        assertNotNull(request)
        assertEquals("+49 30 23125 202", request!!.number)
        assertEquals("Lea Brandt", request.personName)
        assertEquals("fav-lea", request.contactId)
        assertEquals("fernhill", request.phoneSystemId)
        assertEquals(WireCarOrigin.GOOGLE_ASSISTANT, request.origin)
    }

    @Test
    fun keepsNameUnresolvedWhenFirstNameIsAmbiguous() {
        val intent = Intent(Intent.ACTION_VIEW, Uri.parse("neopbx://call?name=Jonas"))
        val request = CarVoiceIntentParser.parse(intent, contacts)

        assertNotNull(request)
        assertNull(request!!.number)
        assertEquals("Jonas", request.personName)
        assertEquals(WireCarOrigin.GOOGLE_ASSISTANT, request.origin)
    }

    @Test
    fun parsesTelCallAndCallbackIntents() {
        val callIntent = Intent(Intent.ACTION_CALL, Uri.parse("tel:+493023125417"))
        val callReq = CarVoiceIntentParser.parse(callIntent, contacts)
        assertEquals("+493023125417", callReq?.number)

        val callbackIntent = Intent(CarVoiceIntentParser.ACTION_TELECOM_CALL_BACK, Uri.parse("tel:03023125234"))
        val callbackReq = CarVoiceIntentParser.parse(callbackIntent, contacts)
        assertEquals("03023125234", callbackReq?.number)
    }

    @Test
    fun ignoresNonCallIntents() {
        val mainIntent = Intent(Intent.ACTION_MAIN)
        assertNull(CarVoiceIntentParser.parse(mainIntent, contacts))
        assertNull(CarVoiceIntentParser.parse(null, contacts))
    }

    @Test
    fun buildsAssistantShortcutWithCallDeepLink() {
        val context = ApplicationProvider.getApplicationContext<android.content.Context>()
        val shortcut = CarContactShortcuts.buildShortcut(context, contacts.first())

        assertEquals("neopbx_call_fav-lea", shortcut.id)
        assertEquals("Lea Brandt", shortcut.shortLabel.toString())
        assertEquals(
            "neopbx://call?contactId=fav-lea&name=Lea%20Brandt&number=%2B49%2030%2023125%20202&phoneSystemId=fernhill",
            shortcut.intent.dataString,
        )
    }

    @Test
    fun pluginCapabilitiesReportAndroidAutoWithoutKeypad() {
        val store = CarDataStore()
        val plugin = NeopbxCarPlugin(store)

        val caps = plugin.getCapabilities()
        assertEquals(WireCarPlatform.ANDROID_AUTO, caps.platform)
        assertTrue(caps.carUiEnabled)
        assertFalse(caps.keypadAllowed)
        assertTrue(caps.voiceCallingSupported)
        assertEquals(3L, caps.maxTabs)
        assertEquals(12L, caps.maxListItems)
    }
}
