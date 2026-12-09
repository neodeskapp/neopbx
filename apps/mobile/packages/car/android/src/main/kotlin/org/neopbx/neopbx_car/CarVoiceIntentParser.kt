package org.neopbx.neopbx_car

import android.content.Intent
import android.net.Uri

/**
 * Parses Google Assistant App Actions, Android Shortcuts and platform call
 * intents into typed [WireCallRequest] objects.
 */
object CarVoiceIntentParser {
    const val ACTION_TELECOM_CALL_BACK = "android.telecom.action.CALL_BACK"
    const val MIME_TYPE_CONTACT_CALL = "vnd.android.cursor.item/vnd.org.neopbx.app.call"
    const val SCHEME_NEOPBX = "neopbx"
    const val HOST_CALL = "call"

    const val EXTRA_PERSON_NAME = "person_name"
    const val EXTRA_CONTACT_ID = "contact_id"
    const val EXTRA_PHONE_SYSTEM_ID = "phone_system_id"

    fun parse(
        intent: Intent?,
        knownContacts: List<WireVoiceContact> = emptyList(),
        allowRawTelIntent: Boolean = true,
    ): WireCallRequest? {
        if (intent == null) {
            return null
        }

        val rawRequest = when {
            intent.data?.scheme == SCHEME_NEOPBX && intent.data?.host == HOST_CALL ->
                parseDeepLink(intent.data!!)
            allowRawTelIntent && (
                intent.action == Intent.ACTION_CALL ||
                    intent.action == ACTION_TELECOM_CALL_BACK
                ) ->
                parseTelIntent(intent)
            intent.action == Intent.ACTION_VIEW && intent.type == MIME_TYPE_CONTACT_CALL ->
                parseContactCallIntent(intent)
            else -> null
        } ?: return null

        return resolveAgainstContacts(rawRequest, knownContacts)
    }

    private fun parseContactCallIntent(intent: Intent): WireCallRequest? {
        val personName = intent.getStringExtra(EXTRA_PERSON_NAME)?.trim()?.takeIf { it.isNotEmpty() }
        val contactId = intent.getStringExtra(EXTRA_CONTACT_ID)?.trim()?.takeIf { it.isNotEmpty() }
        val phoneSystemId = intent.getStringExtra(EXTRA_PHONE_SYSTEM_ID)?.trim()?.takeIf { it.isNotEmpty() }

        if (personName == null && contactId == null) {
            return null
        }

        return WireCallRequest(
            number = null,
            personName = personName,
            contactId = contactId,
            phoneSystemId = phoneSystemId,
            origin = WireCarOrigin.GOOGLE_ASSISTANT,
            trusted = false,
        )
    }

    /**
     * Parses `neopbx://call` App Action / shortcut URIs.
     *
     * Never accepts a raw `number` query parameter: only `contactId` and `name`
     * are accepted and resolved against NeoPBX's known contacts so an external
     * caller cannot dial arbitrary numbers.
     */
    private fun parseDeepLink(uri: Uri): WireCallRequest? {
        val personName = uri.getQueryParameter("name")?.trim()?.takeIf { it.isNotEmpty() }
        val contactId = uri.getQueryParameter("contactId")?.trim()?.takeIf { it.isNotEmpty() }
        val phoneSystemId = uri.getQueryParameter("phoneSystemId")?.trim()?.takeIf { it.isNotEmpty() }

        if (personName == null && contactId == null) {
            return null
        }

        return WireCallRequest(
            number = null,
            personName = personName,
            contactId = contactId,
            phoneSystemId = phoneSystemId,
            origin = WireCarOrigin.GOOGLE_ASSISTANT,
            trusted = false,
        )
    }

    private fun parseTelIntent(intent: Intent): WireCallRequest? {
        val uri = intent.data ?: return null
        if (uri.scheme != "tel") {
            return null
        }
        val number = uri.schemeSpecificPart?.trim()?.takeIf { it.isNotEmpty() } ?: return null
        return WireCallRequest(
            number = number,
            personName = null,
            contactId = null,
            phoneSystemId = intent.getStringExtra(EXTRA_PHONE_SYSTEM_ID)?.trim()?.takeIf { it.isNotEmpty() },
            origin = WireCarOrigin.GOOGLE_ASSISTANT,
            trusted = false,
        )
    }

    private fun resolveAgainstContacts(
        request: WireCallRequest,
        contacts: List<WireVoiceContact>,
    ): WireCallRequest {
        if (request.number != null || contacts.isEmpty()) {
            return request
        }

        val byId = request.contactId?.let { id ->
            contacts.firstOrNull { it.id == id }
        }
        if (byId != null) {
            return request.copy(
                number = byId.number,
                personName = request.personName ?: byId.name,
                contactId = byId.id,
                phoneSystemId = request.phoneSystemId ?: byId.phoneSystemId,
            )
        }

        val query = request.personName?.trim()?.lowercase() ?: return request
        if (query.isEmpty()) {
            return request
        }

        val exactMatches = contacts.filter { it.name.trim().lowercase() == query }
        val matched = when {
            exactMatches.size == 1 -> exactMatches.single()
            exactMatches.isEmpty() -> {
                val prefixMatches = contacts.filter {
                    val lower = it.name.trim().lowercase()
                    lower.startsWith("$query ") || lower == query
                }
                if (prefixMatches.size == 1) prefixMatches.single() else null
            }
            else -> null
        } ?: return request

        return request.copy(
            number = matched.number,
            personName = matched.name,
            contactId = matched.id,
            phoneSystemId = request.phoneSystemId ?: matched.phoneSystemId,
        )
    }
}
