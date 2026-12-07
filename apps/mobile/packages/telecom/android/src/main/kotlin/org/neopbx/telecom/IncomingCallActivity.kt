package org.neopbx.telecom

import android.app.Activity
import android.app.KeyguardManager
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.os.Bundle
import android.view.Gravity
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView

/**
 * Full-screen incoming call activity shown over the lock screen when a call rings.
 *
 * Provides Answer and Decline controls directly on a locked phone without waiting for the Flutter
 * UI to render, then launches the host app on Answer.
 */
class IncomingCallActivity : Activity() {

    private var callId: String? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setShowWhenLocked(true)
        setTurnScreenOn(true)
        renderFromIntent(intent)
    }

    override fun onNewIntent(intent: Intent?) {
        super.onNewIntent(intent)
        if (intent != null) {
            setIntent(intent)
            renderFromIntent(intent)
        }
    }

    private fun renderFromIntent(intent: Intent) {
        val incomingCallId = intent.getStringExtra(EXTRA_CALL_ID)
        if (incomingCallId.isNullOrEmpty()) {
            finish()
            return
        }
        callId = incomingCallId
        val callerName = intent.getStringExtra(EXTRA_CALLER_NAME) ?: "Incoming call"
        val handle = intent.getStringExtra(EXTRA_HANDLE) ?: ""
        val hasVideo = intent.getBooleanExtra(EXTRA_HAS_VIDEO, false)

        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setBackgroundColor(Color.parseColor("#111315"))
            setPadding(48, 96, 48, 96)
        }

        val labelView = TextView(this).apply {
            text = if (hasVideo) "Incoming video call" else "Incoming call"
            textSize = 16f
            setTextColor(Color.parseColor("#B0B7BF"))
            gravity = Gravity.CENTER
        }

        val nameView = TextView(this).apply {
            text = callerName
            textSize = 28f
            setTextColor(Color.WHITE)
            gravity = Gravity.CENTER
            setPadding(0, 16, 0, 8)
        }

        val handleView = TextView(this).apply {
            text = handle
            textSize = 16f
            setTextColor(Color.parseColor("#9BA3AC"))
            gravity = Gravity.CENTER
            setPadding(0, 0, 0, 64)
        }

        val buttonRow = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER
        }

        val declineButton = Button(this).apply {
            text = "Decline"
            setBackgroundColor(Color.parseColor("#C62828"))
            setTextColor(Color.WHITE)
            setOnClickListener {
                dispatchAction(CallActionReceiver.ACTION_DECLINE)
                finish()
            }
        }

        val answerButton = Button(this).apply {
            text = "Answer"
            setBackgroundColor(Color.parseColor("#2E7D32"))
            setTextColor(Color.WHITE)
            setOnClickListener {
                val keyguard = getSystemService(Context.KEYGUARD_SERVICE) as? KeyguardManager
                keyguard?.requestDismissKeyguard(this@IncomingCallActivity, null)
                dispatchAction(CallActionReceiver.ACTION_ANSWER)
                packageManager.getLaunchIntentForPackage(packageName)?.let { launchIntent ->
                    launchIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
                    startActivity(launchIntent)
                }
                finish()
            }
        }

        val declineParams = LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.WRAP_CONTENT,
            LinearLayout.LayoutParams.WRAP_CONTENT,
        ).apply { marginEnd = 32 }

        buttonRow.addView(declineButton, declineParams)
        buttonRow.addView(answerButton)

        root.addView(labelView)
        root.addView(nameView)
        if (handle.isNotBlank() && handle != callerName) {
            root.addView(handleView)
        }
        root.addView(buttonRow)
        setContentView(root)
    }

    private fun dispatchAction(action: String) {
        val activeCallId = callId ?: return
        val intent = Intent(this, CallActionReceiver::class.java).apply {
            this.action = action
            putExtra(CallActionReceiver.EXTRA_CALL_ID, activeCallId)
        }
        sendBroadcast(intent)
    }

    companion object {
        const val EXTRA_CALL_ID = "org.neopbx.telecom.EXTRA_CALL_ID"
        const val EXTRA_CALLER_NAME = "org.neopbx.telecom.EXTRA_CALLER_NAME"
        const val EXTRA_HANDLE = "org.neopbx.telecom.EXTRA_HANDLE"
        const val EXTRA_HAS_VIDEO = "org.neopbx.telecom.EXTRA_HAS_VIDEO"
    }
}
