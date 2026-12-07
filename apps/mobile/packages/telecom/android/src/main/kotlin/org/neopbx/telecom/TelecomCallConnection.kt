package org.neopbx.telecom

import android.net.Uri
import android.os.Build
import android.telecom.CallAudioState
import android.telecom.CallEndpoint
import android.telecom.Connection
import android.telecom.DisconnectCause
import android.telecom.TelecomManager
import android.telecom.VideoProfile

/**
 * Self-managed Android Telecom Connection representing one NeoPBX call.
 *
 * Bridges system actions (answer, reject, hold/unhold from another app or cellular call,
 * disconnect, DTMF, audio endpoint and mute updates) to [TelecomCoordinator].
 */
class TelecomCallConnection(
    val callId: String,
    private val coordinator: TelecomCoordinator,
    private val onDestroyed: (String, TelecomCallConnection) -> Unit,
) : Connection() {

    init {
        connectionProperties = PROPERTY_SELF_MANAGED
        connectionCapabilities =
            CAPABILITY_HOLD or CAPABILITY_SUPPORT_HOLD or CAPABILITY_MUTE
        audioModeIsVoip = true
    }

    fun applyMetadata(
        handle: String?,
        displayName: String?,
        hasVideo: Boolean?,
        supportsHolding: Boolean? = null,
    ) {
        if (!handle.isNullOrEmpty()) {
            val scheme = if (handle.contains("@")) "sip" else "tel"
            setAddress(Uri.fromParts(scheme, handle, null), TelecomManager.PRESENTATION_ALLOWED)
        }
        if (!displayName.isNullOrEmpty()) {
            setCallerDisplayName(displayName, TelecomManager.PRESENTATION_ALLOWED)
        }
        if (hasVideo != null) {
            videoState = if (hasVideo) {
                VideoProfile.STATE_BIDIRECTIONAL
            } else {
                VideoProfile.STATE_AUDIO_ONLY
            }
        }
        if (supportsHolding != null) {
            connectionCapabilities = if (supportsHolding) {
                connectionCapabilities or CAPABILITY_HOLD or CAPABILITY_SUPPORT_HOLD
            } else {
                connectionCapabilities and (CAPABILITY_HOLD or CAPABILITY_SUPPORT_HOLD).inv()
            }
        }
    }

    fun disconnectWithReason(reason: WireEndReason) {
        if (state == STATE_DISCONNECTED) {
            return
        }
        setDisconnected(DisconnectCause(mapDisconnectCause(reason)))
        destroy()
        onDestroyed(callId, this)
    }

    override fun onShowIncomingCallUi() {
        TelecomConnectionService.attachAndSyncConnection(callId, this, coordinator)
        coordinator.onShowIncomingCallUi(callId)
    }

    override fun onAnswer() {
        setActive()
        coordinator.onSystemAnswer(callId)
    }

    override fun onAnswer(videoState: Int) {
        this.videoState = videoState
        setActive()
        coordinator.onSystemAnswer(callId)
    }

    override fun onReject() {
        setDisconnected(DisconnectCause(DisconnectCause.REJECTED))
        destroy()
        onDestroyed(callId, this)
        coordinator.onSystemDecline(callId)
    }

    override fun onReject(rejectReason: Int) {
        onReject()
    }

    override fun onReject(replyMessage: String?) {
        onReject()
    }

    override fun onDisconnect() {
        setDisconnected(DisconnectCause(DisconnectCause.LOCAL))
        destroy()
        onDestroyed(callId, this)
        coordinator.onSystemDisconnect(callId, WireEndReason.LOCAL_ENDED)
    }

    override fun onAbort() {
        setDisconnected(DisconnectCause(DisconnectCause.CANCELED))
        destroy()
        onDestroyed(callId, this)
        coordinator.onSystemDisconnect(callId, WireEndReason.FAILED)
    }

    override fun onHold() {
        setOnHold()
        coordinator.onSystemHold(callId, true)
    }

    override fun onUnhold() {
        setActive()
        coordinator.onSystemHold(callId, false)
    }

    override fun onPlayDtmfTone(c: Char) {
        coordinator.onSystemDtmf(callId, c.toString())
    }

    override fun onSilence() {
        // Silencing the ringtone keeps the incoming notification visible without stopping the call.
    }

    override fun onCallEndpointChanged(callEndpoint: CallEndpoint) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            super.onCallEndpointChanged(callEndpoint)
        }
    }

    override fun onAvailableCallEndpointsChanged(availableEndpoints: MutableList<CallEndpoint>) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            super.onAvailableCallEndpointsChanged(availableEndpoints)
        }
    }

    override fun onMuteStateChanged(isMuted: Boolean) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            super.onMuteStateChanged(isMuted)
            coordinator.onSystemMute(callId, isMuted)
        }
    }

    @Deprecated("Deprecated in Android API 34 in favor of onCallEndpointChanged")
    @Suppress("DEPRECATION")
    override fun onCallAudioStateChanged(state: CallAudioState?) {
        super.onCallAudioStateChanged(state)
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.UPSIDE_DOWN_CAKE && state != null) {
            coordinator.onSystemMute(callId, state.isMuted)
        }
    }

    companion object {
        fun mapDisconnectCause(reason: WireEndReason): Int {
            return when (reason) {
                WireEndReason.REMOTE_ENDED -> DisconnectCause.REMOTE
                WireEndReason.LOCAL_ENDED -> DisconnectCause.LOCAL
                WireEndReason.ANSWERED_ELSEWHERE -> DisconnectCause.ANSWERED_ELSEWHERE
                WireEndReason.DECLINED -> DisconnectCause.REJECTED
                WireEndReason.DECLINED_ELSEWHERE -> DisconnectCause.REJECTED
                WireEndReason.UNANSWERED -> DisconnectCause.MISSED
                WireEndReason.FAILED -> DisconnectCause.ERROR
            }
        }
    }
}
