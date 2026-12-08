package org.neopbx.telecom

/**
 * The texts the Android side shows itself: the screen over the lock screen, the call
 * notifications and their channels. The app sends them from its language files in the person's
 * language (`setLabels` on the channel org.neopbx.telecom/android); the English ones here are
 * only for the moments before the app has run.
 */
object TelecomLabels {
    @Volatile var answer: String = "Answer"
    @Volatile var decline: String = "Decline"
    @Volatile var incomingCall: String = "Incoming call"
    @Volatile var incomingVideoCall: String = "Incoming video call"
    @Volatile var inCall: String = "In a call"
    @Volatile var onHold: String = "On hold"
    @Volatile var muted: String = "Muted"
    @Volatile var onHoldMuted: String = "On hold, muted"
    @Volatile var channelIncoming: String = "Incoming calls"
    @Volatile var channelOngoing: String = "Ongoing calls"

    /** Applies the labels the app sent; unknown or empty values keep the current text. */
    fun apply(values: Map<*, *>) {
        fun pick(key: String, current: String): String =
            (values[key] as? String)?.trim()?.takeIf { it.isNotEmpty() } ?: current
        answer = pick("answer", answer)
        decline = pick("decline", decline)
        incomingCall = pick("incomingCall", incomingCall)
        incomingVideoCall = pick("incomingVideoCall", incomingVideoCall)
        inCall = pick("inCall", inCall)
        onHold = pick("onHold", onHold)
        muted = pick("muted", muted)
        onHoldMuted = pick("onHoldMuted", onHoldMuted)
        channelIncoming = pick("channelIncoming", channelIncoming)
        channelOngoing = pick("channelOngoing", channelOngoing)
    }
}
