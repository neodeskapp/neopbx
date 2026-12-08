package org.neopbx.app

import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.embedding.engine.dart.DartExecutor

class MainActivity : FlutterFragmentActivity() {
    private val browserSignIn = BrowserSignIn(this)
    private val passkeySignIn = PasskeySignIn(this)
    private val enrolment = Enrolment(this)
    private val permissions = Permissions(this)
    private val appSecurity = AppSecurity(this)
    private val diagnostics = Diagnostics(this)
    private val chatPlatform = ChatPlatform(this)
    private val chatNotifications = ChatNotifications(this)
    private val deviceContacts = DeviceContacts(this)
    private val recordingAudio by lazy { RecordingAudio(applicationContext) }
    private val installKey by lazy { InstallKey(applicationContext) }
    private val phonePlatform by lazy { PhonePlatform(this) }
    private val dialClipboard by lazy { DialClipboard(this) }

    override fun onCreate(savedInstanceState: Bundle?) {
        // Telecom owns Android audio focus, mode and communication device routing;
        // disable FlutterWebRTC's internal AudioSwitch so it never steals focus.
        com.cloudwebrtc.webrtc.audio.AudioSwitchManager.setAudioSessionManagementEnabled(false)
        ensureEngine()
        super.onCreate(savedInstanceState)
        // Fail closed for app-switcher snapshots before Flutter renders frame 1.
        appSecurity.applyProtection(enabled = true, blockScreenshots = false)
        browserSignIn.registerLauncher()
        enrolment.registerLaunchers()
        if (enrolment.handleIntent(intent)) {
            clearConsumedIntent(intent)
        } else {
            chatNotifications.handleIntent(intent)
        }
    }

    /**
     * The app's Flutter engine, which runs the calls (SIP and WebRTC in Dart), belongs to the
     * process, not to this activity. Android destroys a background activity when it needs the
     * memory (and "Don't keep activities" always does); an engine destroyed with it would end
     * every call. The call's foreground service keeps the process, so the engine and the call
     * live on, and the next activity shows the same engine again.
     */
    private fun ensureEngine() {
        val cache = FlutterEngineCache.getInstance()
        if (cache.contains(ENGINE_ID)) return
        val engine = FlutterEngine(applicationContext)
        engine.dartExecutor.executeDartEntrypoint(DartExecutor.DartEntrypoint.createDefault())
        cache.put(ENGINE_ID, engine)
    }

    override fun getCachedEngineId(): String = ENGINE_ID

    override fun shouldDestroyEngineWithHost(): Boolean = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // The app's own platform channels (docs/mobile.md, "How to add a platform channel").
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        browserSignIn.attach(messenger)
        passkeySignIn.attach(messenger)
        enrolment.attach(messenger)
        permissions.attach(messenger)
        appSecurity.attach(messenger)
        diagnostics.attach(messenger)
        chatPlatform.attach(messenger)
        chatNotifications.attach(messenger)
        deviceContacts.attach(messenger)
        recordingAudio.attach(messenger)
        installKey.attach(messenger)
        phonePlatform.attach(messenger)
        dialClipboard.attach(messenger)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        if (browserSignIn.handleRedirect(intent) || enrolment.handleIntent(intent)) {
            clearConsumedIntent(intent)
        } else {
            chatNotifications.handleIntent(intent)
        }
    }

    private fun clearConsumedIntent(consumed: Intent?) {
        consumed?.data = null
        setIntent(Intent(Intent.ACTION_MAIN))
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
        passkeySignIn.detach()
        enrolment.detach()
        chatNotifications.detach()
        recordingAudio.releasePlayer()
        deviceContacts.dispose()
        installKey.dispose()
        phonePlatform.detach()
        dialClipboard.detach()
        super.onDestroy()
    }

    companion object {
        private const val ENGINE_ID = "org.neopbx.app.engine"
    }
}
