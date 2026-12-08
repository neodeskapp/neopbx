package org.neopbx.app

import android.app.Activity
import android.os.CancellationSignal
import android.os.Handler
import android.os.Looper
import androidx.credentials.CredentialManager
import androidx.credentials.CredentialManagerCallback
import androidx.credentials.GetCredentialRequest
import androidx.credentials.GetCredentialResponse
import androidx.credentials.GetPublicKeyCredentialOption
import androidx.credentials.PublicKeyCredential
import androidx.credentials.exceptions.GetCredentialCancellationException
import androidx.credentials.exceptions.GetCredentialException
import androidx.credentials.exceptions.GetCredentialUnsupportedException
import androidx.credentials.exceptions.NoCredentialException
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

/**
 * The channel org.neopbx.app/passkey: asserts a passkey through Android's
 * Credential Manager API and returns the W3C WebAuthn assertion JSON string,
 * or null when the person cancelled.
 */
class PasskeySignIn(private val activity: Activity) {
    private val mainHandler = Handler(Looper.getMainLooper())
    private val executor = Executors.newSingleThreadExecutor()
    private var channel: MethodChannel? = null
    private var activeCancellation: CancellationSignal? = null

    fun attach(messenger: BinaryMessenger) {
        val ch = MethodChannel(messenger, "org.neopbx.app/passkey")
        channel = ch
        ch.setMethodCallHandler { call, result ->
            if (call.method != "getAssertion") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            val requestJson = call.argument<String>("requestJson")
            if (requestJson.isNullOrBlank()) {
                result.error("bad_arguments", "requestJson is required", null)
                return@setMethodCallHandler
            }
            activeCancellation?.cancel()
            val cancellation = CancellationSignal()
            activeCancellation = cancellation

            val option = try {
                GetPublicKeyCredentialOption(requestJson)
            } catch (e: Exception) {
                activeCancellation = null
                result.error("passkey_failed", e.message, null)
                return@setMethodCallHandler
            }
            val request = GetCredentialRequest.Builder()
                .addCredentialOption(option)
                .build()

            val manager = CredentialManager.create(activity)
            manager.getCredentialAsync(
                context = activity,
                request = request,
                cancellationSignal = cancellation,
                executor = executor,
                callback = object : CredentialManagerCallback<GetCredentialResponse, GetCredentialException> {
                    override fun onResult(response: GetCredentialResponse) {
                        mainHandler.post {
                            if (activeCancellation === cancellation) {
                                activeCancellation = null
                            }
                            val credential = response.credential
                            if (credential is PublicKeyCredential) {
                                result.success(credential.authenticationResponseJson)
                            } else {
                                result.error("passkey_failed", "Unexpected credential type.", null)
                            }
                        }
                    }

                    override fun onError(e: GetCredentialException) {
                        mainHandler.post {
                            if (activeCancellation === cancellation) {
                                activeCancellation = null
                            }
                            when (e) {
                                is GetCredentialCancellationException -> result.success(null)
                                is NoCredentialException -> result.error("no_credential", null, null)
                                is GetCredentialUnsupportedException -> result.error("unsupported", null, null)
                                else -> result.error("passkey_failed", e.message, null)
                            }
                        }
                    }
                },
            )
        }
    }

    fun detach() {
        channel?.setMethodCallHandler(null)
        channel = null
        activeCancellation?.cancel()
        activeCancellation = null
        mainHandler.removeCallbacksAndMessages(null)
        executor.shutdown()
    }
}
