package org.neopbx.telecom

/**
 * Extension point for Android Auto browsing templates (recent calls, favourites, contacts).
 *
 * Incoming and active calls on Android Auto are already supported by [TelecomConnectionService],
 * [CallNotificationManager] (CallStyle notifications) and res/xml/automotive_app_desc.xml
 * (<uses name="notification" />).
 *
 * The mobile-car-video workstream adds CarAppService and <uses name="template" /> and can
 * register a delegate on [TelecomRuntime.androidAutoBrowsingHook] to share live call state.
 */
interface AndroidAutoBrowsingHook {
    fun onCarConnected()
    fun onCarDisconnected()
}
