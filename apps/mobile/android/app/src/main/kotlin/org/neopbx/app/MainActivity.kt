package org.neopbx.app

import android.content.Intent
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterFragmentActivity() {
    private val browserSignIn = BrowserSignIn(this)
    private val permissions = Permissions(this)
    private val appSecurity = AppSecurity(this)
    private val diagnostics = Diagnostics(this)

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // The app's own platform channels (docs/mobile.md, "How to add a platform channel").
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        browserSignIn.attach(messenger)
        permissions.attach(messenger)
        appSecurity.attach(messenger)
        diagnostics.attach(messenger)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        browserSignIn.handleRedirect(intent)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        this.permissions.handleRequestResult(requestCode, grantResults)
    }
}
