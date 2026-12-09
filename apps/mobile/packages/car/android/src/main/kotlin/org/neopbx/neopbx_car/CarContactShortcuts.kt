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
    /**
     * A random value of this install that only the app's own shortcut intents carry. Shortcut
     * intents are returned to the app that published them only, so another app cannot copy it;
     * a `neopbx://call` without it was not started from one of these shortcuts.
     */
    const val EXTRA_SHORTCUT_TOKEN = "org.neopbx.car.SHORTCUT_TOKEN"
    private const val PREFS = "org.neopbx.car"
    private const val PREF_TOKEN = "shortcut_token"
    private const val SHORTCUT_PREFIX = "neopbx_call_"
    private const val CAPABILITY_CREATE_CALL = "actions.intent.CREATE_CALL"
    private const val PARAM_PARTICIPANT_NAME = "call.participant.name"

    fun buildShortcut(
        context: Context,
        contact: WireVoiceContact,
    ): ShortcutInfoCompat {
        val uri = Uri.Builder()
            .scheme(CarVoiceIntentParser.SCHEME_NEOPBX)
            .authority(CarVoiceIntentParser.HOST_CALL)
            .appendQueryParameter("contactId", contact.id)
            .appendQueryParameter("name", contact.name)
            .appendQueryParameter("phoneSystemId", contact.phoneSystemId)
            .build()

        val intent = Intent(Intent.ACTION_VIEW, uri).apply {
            setPackage(context.packageName)
            putExtra(EXTRA_SHORTCUT_TOKEN, shortcutToken(context))
        }

        val person = Person.Builder()
            .setName(contact.name)
            .setKey(contact.id)
            .build()

        return ShortcutInfoCompat.Builder(context, "$SHORTCUT_PREFIX${contact.id}")
            .setShortLabel(contact.name)
            .setLongLabel(contact.name)
            .setIcon(IconCompat.createWithResource(context, R.drawable.ic_neopbx_car_call))
            .setPerson(person)
            .setLongLived(true)
            .setIntent(intent)
            .addCapabilityBinding(
                CAPABILITY_CREATE_CALL,
                PARAM_PARTICIPANT_NAME,
                listOf(contact.name),
            )
            .build()
    }

    fun syncShortcuts(
        context: Context,
        contacts: List<WireVoiceContact>,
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

    /** The install's shortcut token, made once and kept in the app's private preferences. */
    @Synchronized
    fun shortcutToken(context: Context): String {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        prefs.getString(PREF_TOKEN, null)?.let { return it }
        val bytes = ByteArray(16).also { java.security.SecureRandom().nextBytes(it) }
        val token = bytes.joinToString("") { "%02x".format(it) }
        prefs.edit().putString(PREF_TOKEN, token).apply()
        return token
    }

    /** Whether [intent] is one of the app's own shortcuts: it carries the install's token. */
    fun isOwnShortcut(context: Context, intent: Intent): Boolean {
        val given = intent.getStringExtra(EXTRA_SHORTCUT_TOKEN) ?: return false
        return java.security.MessageDigest.isEqual(
            given.toByteArray(Charsets.UTF_8),
            shortcutToken(context).toByteArray(Charsets.UTF_8),
        )
    }
}
