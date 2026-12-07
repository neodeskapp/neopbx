package org.neopbx.telecom

import android.content.ComponentName
import android.content.Context
import android.net.Uri
import android.os.Bundle
import android.telecom.Connection
import android.telecom.ConnectionRequest
import android.telecom.ConnectionService
import android.telecom.DisconnectCause
import android.telecom.PhoneAccount
import android.telecom.PhoneAccountHandle
import android.telecom.TelecomManager
import android.telecom.VideoProfile
import java.util.UUID
import java.util.concurrent.ConcurrentHashMap

/**
 * Self-managed ConnectionService integrating NeoPBX calls with Android Telecom.
 */
class TelecomConnectionService : ConnectionService() {

    override fun onCreateIncomingConnection(
        connectionManagerPhoneAccount: PhoneAccountHandle?,
        request: ConnectionRequest?,
    ): Connection {
        val extras = request?.extras ?: Bundle.EMPTY
        val explicitCallId = extras.getString(EXTRA_CALL_ID)
        val callId = explicitCallId ?: UUID.randomUUID().toString()
        val coordinator = TelecomRuntime.getCoordinator(applicationContext)
        val managed = coordinator.getCall(callId)
        if (explicitCallId != null && managed == null) {
            // The call already ended before Telecom bound ConnectionService.
            return Connection.createCanceledConnection()
        }

        val handle = managed?.handle
            ?: extras.getString(EXTRA_HANDLE)
            ?: request?.address?.schemeSpecificPart
            ?: ""
        val displayName = managed?.displayName ?: extras.getString(EXTRA_DISPLAY_NAME)
        val hasVideo = managed?.hasVideo ?: extras.getBoolean(EXTRA_HAS_VIDEO, false)

        val connection = TelecomCallConnection(
            callId = callId,
            coordinator = coordinator,
            onDestroyed = { destroyedId -> ConnectionRegistry.remove(destroyedId) },
        )
        connection.applyMetadata(handle = handle, displayName = displayName, hasVideo = hasVideo)
        when {
            managed?.isHeld == true -> connection.setOnHold()
            managed?.isConnected == true -> connection.setActive()
            else -> connection.setRinging()
        }
        ConnectionRegistry.put(callId, connection)
        return connection
    }

    override fun onCreateIncomingConnectionFailed(
        connectionManagerPhoneAccount: PhoneAccountHandle?,
        request: ConnectionRequest?,
    ) {
        val callId = request?.extras?.getString(EXTRA_CALL_ID) ?: return
        TelecomRuntime.getCoordinator(applicationContext).onSystemConnectionFailed(callId)
    }

    override fun onCreateOutgoingConnection(
        connectionManagerPhoneAccount: PhoneAccountHandle?,
        request: ConnectionRequest?,
    ): Connection {
        val extras = request?.extras ?: Bundle.EMPTY
        val explicitCallId = extras.getString(EXTRA_CALL_ID)
        val callId = explicitCallId ?: UUID.randomUUID().toString()
        val handle = extras.getString(EXTRA_HANDLE) ?: request?.address?.schemeSpecificPart ?: ""
        val displayName = extras.getString(EXTRA_DISPLAY_NAME)
        val hasVideo = extras.getBoolean(
            EXTRA_HAS_VIDEO,
            request?.videoState == VideoProfile.STATE_BIDIRECTIONAL,
        )

        val coordinator = TelecomRuntime.getCoordinator(applicationContext)
        if (explicitCallId != null && coordinator.getCall(callId) == null) {
            return Connection.createCanceledConnection()
        }
        coordinator.onSystemOutgoingCallCreated(callId, handle, hasVideo)
        val managed = coordinator.getCall(callId)
        val connection = TelecomCallConnection(
            callId = callId,
            coordinator = coordinator,
            onDestroyed = { destroyedId -> ConnectionRegistry.remove(destroyedId) },
        )
        connection.applyMetadata(
            handle = managed?.handle ?: handle,
            displayName = managed?.displayName ?: displayName,
            hasVideo = managed?.hasVideo ?: hasVideo,
        )
        when {
            managed?.isHeld == true -> connection.setOnHold()
            managed?.isConnected == true -> connection.setActive()
            else -> connection.setDialing()
        }
        ConnectionRegistry.put(callId, connection)
        return connection
    }

    override fun onCreateOutgoingConnectionFailed(
        connectionManagerPhoneAccount: PhoneAccountHandle?,
        request: ConnectionRequest?,
    ) {
        val callId = request?.extras?.getString(EXTRA_CALL_ID) ?: return
        TelecomRuntime.getCoordinator(applicationContext).onSystemConnectionFailed(callId)
    }

    companion object {
        const val ACCOUNT_ID = "neopbx_self_managed"
        const val EXTRA_CALL_ID = "org.neopbx.telecom.EXTRA_CALL_ID"
        const val EXTRA_HANDLE = "org.neopbx.telecom.EXTRA_HANDLE"
        const val EXTRA_DISPLAY_NAME = "org.neopbx.telecom.EXTRA_DISPLAY_NAME"
        const val EXTRA_HAS_VIDEO = "org.neopbx.telecom.EXTRA_HAS_VIDEO"

        fun phoneAccountHandle(context: Context): PhoneAccountHandle {
            return PhoneAccountHandle(
                ComponentName(context.applicationContext, TelecomConnectionService::class.java),
                ACCOUNT_ID,
            )
        }
    }
}

/** Process-wide active Connection lookup keyed by callId. */
internal object ConnectionRegistry {
    private val connections = ConcurrentHashMap<String, TelecomCallConnection>()

    fun put(callId: String, connection: TelecomCallConnection) {
        connections[callId] = connection
    }

    fun get(callId: String): TelecomCallConnection? = connections[callId]

    fun remove(callId: String) {
        connections.remove(callId)
    }
}

/** Production [TelecomPlatformPort] backed by Android's [TelecomManager]. */
class AndroidTelecomAdapter(context: Context) : TelecomPlatformPort {
    private val appContext = context.applicationContext
    private val telecomManager =
        appContext.getSystemService(Context.TELECOM_SERVICE) as TelecomManager
    private val accountHandle: PhoneAccountHandle =
        TelecomConnectionService.phoneAccountHandle(appContext)
    @Volatile
    private var accountRegistered = false

    override fun registerPhoneAccount(config: WireTelecomConfig) {
        var capabilities = PhoneAccount.CAPABILITY_SELF_MANAGED
        if (config.supportsVideo) {
            capabilities = capabilities or PhoneAccount.CAPABILITY_VIDEO_CALLING
        }
        val extras = Bundle().apply {
            putBoolean(PhoneAccount.EXTRA_LOG_SELF_MANAGED_CALLS, config.includesCallsInRecents)
        }
        val account = PhoneAccount.Builder(accountHandle, config.appName)
            .setCapabilities(capabilities)
            .setExtras(extras)
            .addSupportedUriScheme(PhoneAccount.SCHEME_TEL)
            .addSupportedUriScheme(PhoneAccount.SCHEME_SIP)
            .build()
        try {
            telecomManager.registerPhoneAccount(account)
            accountRegistered = true
        } catch (_: SecurityException) {
            accountRegistered = false
        } catch (_: UnsupportedOperationException) {
            accountRegistered = false
        }
    }

    override fun isPhoneAccountEnabled(): Boolean {
        return try {
            val account = telecomManager.getPhoneAccount(accountHandle)
            account != null || accountRegistered
        } catch (_: SecurityException) {
            accountRegistered
        }
    }

    override fun addNewIncomingCall(
        callId: String,
        handle: String,
        handleType: WireHandleType,
        displayName: String?,
        hasVideo: Boolean,
    ) {
        ensureRegistered()
        val extras = Bundle().apply {
            putString(TelecomConnectionService.EXTRA_CALL_ID, callId)
            putString(TelecomConnectionService.EXTRA_HANDLE, handle)
            putString(TelecomConnectionService.EXTRA_DISPLAY_NAME, displayName)
            putBoolean(TelecomConnectionService.EXTRA_HAS_VIDEO, hasVideo)
            putParcelable(
                TelecomManager.EXTRA_INCOMING_CALL_ADDRESS,
                buildAddressUri(handle, handleType),
            )
            if (hasVideo) {
                putInt(TelecomManager.EXTRA_INCOMING_VIDEO_STATE, VideoProfile.STATE_BIDIRECTIONAL)
            }
        }
        try {
            telecomManager.addNewIncomingCall(accountHandle, extras)
        } catch (_: SecurityException) {
            // Device or emulator without full telecom telephony stack still shows notification.
        } catch (_: UnsupportedOperationException) {
            // Handled via notification fallback on headless emulators.
        }
    }

    override fun placeOutgoingCall(
        callId: String,
        handle: String,
        handleType: WireHandleType,
        displayName: String?,
        hasVideo: Boolean,
    ) {
        ensureRegistered()
        val callExtras = Bundle().apply {
            putString(TelecomConnectionService.EXTRA_CALL_ID, callId)
            putString(TelecomConnectionService.EXTRA_HANDLE, handle)
            putString(TelecomConnectionService.EXTRA_DISPLAY_NAME, displayName)
            putBoolean(TelecomConnectionService.EXTRA_HAS_VIDEO, hasVideo)
        }
        val extras = Bundle().apply {
            putParcelable(TelecomManager.EXTRA_PHONE_ACCOUNT_HANDLE, accountHandle)
            putBundle(TelecomManager.EXTRA_OUTGOING_CALL_EXTRAS, callExtras)
            if (hasVideo) {
                putInt(TelecomManager.EXTRA_START_CALL_WITH_VIDEO_STATE, VideoProfile.STATE_BIDIRECTIONAL)
            }
        }
        try {
            telecomManager.placeCall(buildAddressUri(handle, handleType), extras)
        } catch (_: SecurityException) {
            // Handled gracefully when MANAGE_OWN_CALLS is restricted on emulator images.
        } catch (_: UnsupportedOperationException) {
            // Handled gracefully on devices without telephony.
        }
    }

    override fun updateConnection(
        callId: String,
        displayName: String?,
        handle: String?,
        hasVideo: Boolean?,
        supportsHolding: Boolean?,
    ) {
        ConnectionRegistry.get(callId)?.applyMetadata(
            handle = handle,
            displayName = displayName,
            hasVideo = hasVideo,
            supportsHolding = supportsHolding,
        )
    }

    override fun markConnectionDialing(callId: String) {
        ConnectionRegistry.get(callId)?.setDialing()
    }

    override fun markConnectionActive(callId: String) {
        ConnectionRegistry.get(callId)?.setActive()
    }

    override fun markConnectionHeld(callId: String, held: Boolean) {
        val connection = ConnectionRegistry.get(callId) ?: return
        if (held) {
            connection.setOnHold()
        } else {
            connection.setActive()
        }
    }

    override fun markConnectionMuted(callId: String, muted: Boolean) {
        // Mute state is tracked in Connection and AudioManager; no direct mutator on Connection.
    }

    override fun disconnectConnection(callId: String, reason: WireEndReason) {
        ConnectionRegistry.get(callId)?.disconnectWithReason(reason)
    }

    private fun ensureRegistered() {
        if (!accountRegistered) {
            registerPhoneAccount(TelecomRuntime.getCoordinator(appContext).currentConfig())
        }
    }

    private fun buildAddressUri(handle: String, handleType: WireHandleType): Uri {
        val scheme = when (handleType) {
            WireHandleType.PHONE_NUMBER -> PhoneAccount.SCHEME_TEL
            WireHandleType.GENERIC, WireHandleType.EMAIL -> PhoneAccount.SCHEME_SIP
        }
        return Uri.fromParts(scheme, handle.ifBlank { "unknown" }, null)
    }
}
