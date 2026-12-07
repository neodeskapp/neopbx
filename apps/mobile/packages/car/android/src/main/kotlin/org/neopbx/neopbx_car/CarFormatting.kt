package org.neopbx.neopbx_car

import android.app.KeyguardManager
import android.content.Context
import android.os.UserManager

/**
 * Pure formatting and limit helpers shared across Android Auto screens.
 *
 * Follows the Quiet design wording rules: plain text, sentence case, comma
 * separators instead of middle dots, and bounded list lengths.
 */
object CarFormatting {
    const val MIN_LIST_ITEMS = 1
    const val HARD_MAX_LIST_ITEMS = 12
    const val DEFAULT_MAX_PANE_ROWS = 4
    const val MAX_CONTACT_NUMBERS = 4
    const val MAX_PANE_ACTIONS = 2

    fun isUserUnlocked(context: Context): Boolean {
        val userManager = context.getSystemService(UserManager::class.java)
        return userManager?.isUserUnlocked ?: true
    }

    fun isPhoneLocked(context: Context): Boolean {
        if (!isUserUnlocked(context)) {
            return true
        }
        val keyguardManager = context.getSystemService(KeyguardManager::class.java)
        return keyguardManager?.isDeviceLocked == true
    }

    fun clampPaneRowLimit(hostLimit: Int): Int {
        if (hostLimit < MIN_LIST_ITEMS) {
            return MIN_LIST_ITEMS
        }
        return minOf(hostLimit, HARD_MAX_LIST_ITEMS)
    }

    fun clampListLimit(hostLimit: Int): Int {
        if (hostLimit < MIN_LIST_ITEMS) {
            return MIN_LIST_ITEMS
        }
        if (hostLimit > HARD_MAX_LIST_ITEMS) {
            return HARD_MAX_LIST_ITEMS
        }
        return hostLimit
    }

    fun hasMultiplePhoneSystems(snapshot: WireCarSnapshot): Boolean {
        val ids = LinkedHashSet<String>()
        for (item in snapshot.favourites) {
            if (item.phoneSystemId.isNotBlank()) ids.add(item.phoneSystemId)
        }
        for (item in snapshot.recentCalls) {
            if (item.phoneSystemId.isNotBlank()) ids.add(item.phoneSystemId)
        }
        for (item in snapshot.voicemails) {
            if (item.phoneSystemId.isNotBlank()) ids.add(item.phoneSystemId)
        }
        return ids.size > 1
    }

    fun joinAttributes(vararg parts: String?): String {
        return parts
            .asSequence()
            .mapNotNull { it?.trim() }
            .filter { it.isNotEmpty() }
            .joinToString(", ")
    }

    fun favouriteSubtitle(
        favourite: WireFavourite,
        showPhoneSystem: Boolean,
    ): String {
        return joinAttributes(
            favourite.number,
            favourite.subtitle,
            if (showPhoneSystem) favourite.phoneSystemName else null,
        )
    }

    fun directionLabel(direction: WireCallDirection, strings: WireCarStrings): String {
        return when (direction) {
            WireCallDirection.INCOMING -> strings.incomingLabel
            WireCallDirection.OUTGOING -> strings.outgoingLabel
            WireCallDirection.MISSED -> strings.missedLabel
        }
    }

    fun recentCallSubtitle(
        call: WireRecentCall,
        strings: WireCarStrings,
        showPhoneSystem: Boolean,
    ): String {
        return joinAttributes(
            directionLabel(call.direction, strings),
            call.number,
            call.time,
            if (showPhoneSystem) call.phoneSystemName else null,
        )
    }

    fun voicemailSubtitle(
        voicemail: WireVoicemail,
        strings: WireCarStrings,
        showPhoneSystem: Boolean,
    ): String {
        return joinAttributes(
            if (!voicemail.heard) strings.newVoicemailLabel else null,
            voicemail.time,
            voicemail.duration,
            if (showPhoneSystem) voicemail.phoneSystemName else null,
        )
    }

    fun allNumbersForFavourite(
        favourite: WireFavourite,
        strings: WireCarStrings,
    ): List<WirePhoneNumber> {
        val numbers = mutableListOf(
            WirePhoneNumber(
                label = strings.callAction,
                number = favourite.number,
            ),
        )
        for (extra in favourite.additionalNumbers) {
            if (numbers.size >= MAX_CONTACT_NUMBERS) {
                break
            }
            if (extra.number.isNotBlank()) {
                numbers.add(extra)
            }
        }
        return numbers
    }
}
