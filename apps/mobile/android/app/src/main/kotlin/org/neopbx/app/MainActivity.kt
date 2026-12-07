package org.neopbx.app

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private val browserSignIn = BrowserSignIn(this)
    private val deviceContacts = DeviceContacts(this)
    private val recordingAudio by lazy { RecordingAudio(applicationContext) }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // The app's own platform channels (docs/mobile.md, "How to add a platform channel").
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        browserSignIn.attach(messenger)
        deviceContacts.attach(messenger)
        recordingAudio.attach(messenger)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        browserSignIn.handleRedirect(intent)
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        if (!deviceContacts.handlePermissionsResult(requestCode, permissions, grantResults)) {
            super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        }
    }

    override fun onDestroy() {
        recordingAudio.releasePlayer()
        deviceContacts.dispose()
        super.onDestroy()
    }
}
