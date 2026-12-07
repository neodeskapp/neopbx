package org.neopbx.app

import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterFragmentActivity() {
    private val browserSignIn = BrowserSignIn(this)
    private val permissions = Permissions(this)
    private val appSecurity = AppSecurity(this)
    private val diagnostics = Diagnostics(this)
    private val chatPlatform = ChatPlatform(this)
    private val chatNotifications = ChatNotifications(this)
    private val deviceContacts = DeviceContacts(this)
    private val recordingAudio by lazy { RecordingAudio(applicationContext) }
    private val phonePlatform by lazy { PhonePlatform(this) }

    override fun onCreate(savedInstanceState: Bundle?) {
        // Telecom owns Android audio focus, mode and communication device routing;
        // disable FlutterWebRTC's internal AudioSwitch so it never steals focus.
        com.cloudwebrtc.webrtc.audio.AudioSwitchManager.setAudioSessionManagementEnabled(false)
        super.onCreate(savedInstanceState)
        // Fail closed for app-switcher snapshots before Flutter renders frame 1.
        appSecurity.applyProtection(enabled = true, blockScreenshots = false)
        chatNotifications.handleIntent(intent)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // The app's own platform channels (docs/mobile.md, "How to add a platform channel").
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        browserSignIn.attach(messenger)
        permissions.attach(messenger)
        appSecurity.attach(messenger)
        diagnostics.attach(messenger)
        chatPlatform.attach(messenger)
        chatNotifications.attach(messenger)
        deviceContacts.attach(messenger)
        recordingAudio.attach(messenger)
        phonePlatform.attach(messenger)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        if (!browserSignIn.handleRedirect(intent)) {
            chatNotifications.handleIntent(intent)
        }
    }

    override fun onPause() {
        browserSignIn.onActivityPaused()
        super.onPause()
    }

    override fun onResume() {
        super.onResume()
        browserSignIn.onActivityResumed()
    }

    @Deprecated("Overrides FlutterFragmentActivity.onActivityResult for document/camera pickers and contacts.")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (chatPlatform.handleActivityResult(requestCode, resultCode, data)) return
        if (deviceContacts.handleActivityResult(requestCode, resultCode)) return
        @Suppress("DEPRECATION")
        super.onActivityResult(requestCode, resultCode, data)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        if (deviceContacts.handlePermissionsResult(requestCode, permissions, grantResults)) return
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        this.permissions.handleRequestResult(requestCode, grantResults)
    }

    override fun onDestroy() {
        browserSignIn.detach()
        chatNotifications.detach()
        recordingAudio.releasePlayer()
        deviceContacts.dispose()
        phonePlatform.detach()
        super.onDestroy()
    }
}
