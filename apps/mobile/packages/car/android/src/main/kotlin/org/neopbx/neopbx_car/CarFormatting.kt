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
}
