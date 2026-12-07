package org.neopbx.app

import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private val browserSignIn = BrowserSignIn(this)
    private val chatPlatform = ChatPlatform(this)
    private val chatNotifications = ChatNotifications(this)

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        chatNotifications.handleIntent(intent)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // The app's own platform channels (docs/mobile.md, "How to add a platform channel").
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        browserSignIn.attach(messenger)
        chatPlatform.attach(messenger)
        chatNotifications.attach(messenger)
    }

    override fun onDestroy() {
        chatNotifications.detach()
        super.onDestroy()
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        browserSignIn.handleRedirect(intent)
        chatNotifications.handleIntent(intent)
    }

    @Deprecated("Overrides FlutterActivity.onActivityResult for document/camera pickers.")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (chatPlatform.handleActivityResult(requestCode, resultCode, data)) return
        @Suppress("DEPRECATION")
        super.onActivityResult(requestCode, resultCode, data)
    }
}
