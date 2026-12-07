package org.neopbx.neopbx_car

import android.content.Context
import android.content.Intent
import android.net.Uri
import androidx.core.app.Person
import androidx.core.content.pm.ShortcutInfoCompat
import androidx.core.content.pm.ShortcutManagerCompat
import androidx.core.graphics.drawable.IconCompat

/**
 * Publishes dynamic Android shortcuts bound to the Google Assistant
 * `actions.intent.CREATE_CALL` capability so drivers can say
 * "Call Lea with NeoPBX".
 */
object CarContactShortcuts {
    private const val SHORTCUT_PREFIX = "neopbx_call_"
    private const val CAPABILITY_CREATE_CALL = "actions.intent.CREATE_CALL"
    private const val PARAM_PARTICIPANT_NAME = "call.participant.name"

    fun buildShortcut(
        context: Context,
        favourite: WireFavourite,
    ): ShortcutInfoCompat {
        val uri = Uri.Builder()
            .scheme(CarVoiceIntentParser.SCHEME_NEOPBX)
            .authority(CarVoiceIntentParser.HOST_CALL)
            .appendQueryParameter("contactId", favourite.id)
            .appendQueryParameter("name", favourite.name)
            .appendQueryParameter("number", favourite.number)
            .appendQueryParameter("phoneSystemId", favourite.phoneSystemId)
            .build()

        val intent = Intent(Intent.ACTION_VIEW, uri).apply {
            setPackage(context.packageName)
        }

        val person = Person.Builder()
            .setName(favourite.name)
            .setKey(favourite.id)
            .build()

        return ShortcutInfoCompat.Builder(context, "$SHORTCUT_PREFIX${favourite.id}")
            .setShortLabel(favourite.name)
            .setLongLabel(favourite.name)
            .setIcon(IconCompat.createWithResource(context, R.drawable.ic_neopbx_car_call))
            .setPerson(person)
            .setLongLived(true)
            .setIntent(intent)
            .addCapabilityBinding(
                CAPABILITY_CREATE_CALL,
                PARAM_PARTICIPANT_NAME,
                listOf(favourite.name),
            )
            .build()
    }

    fun syncShortcuts(
        context: Context,
        contacts: List<WireFavourite>,
    ) {
        val maxShortcuts = runCatching {
            ShortcutManagerCompat.getMaxShortcutCountPerActivity(context)
        }.getOrDefault(4).coerceIn(1, 10)

        runCatching {
            val existingIds = ShortcutManagerCompat.getDynamicShortcuts(context)
                .map { it.id }
                .filter { it.startsWith(SHORTCUT_PREFIX) }
            if (existingIds.isNotEmpty()) {
                ShortcutManagerCompat.removeDynamicShortcuts(context, existingIds)
            }
            for (contact in contacts.take(maxShortcuts)) {
                if (contact.id.isBlank() || contact.name.isBlank()) {
                    continue
                }
                ShortcutManagerCompat.pushDynamicShortcut(
                    context,
                    buildShortcut(context, contact),
                )
            }
        }
    }
}
