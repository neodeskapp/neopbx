package org.neopbx.app

import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyInfo
import android.security.keystore.KeyPermanentlyInvalidatedException
import android.security.keystore.KeyProperties
import android.security.keystore.StrongBoxUnavailableException
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.math.BigInteger
import java.security.KeyFactory
import java.security.KeyPairGenerator
import java.security.KeyStore
import java.security.PrivateKey
import java.security.Signature
import java.security.UnrecoverableKeyException
import java.security.interfaces.ECPublicKey
import java.security.spec.ECGenParameterSpec
import java.util.concurrent.Executors

/**
 * The channel org.neopbx.app/install_key: generates and uses non-exportable
 * P-256 signing keys inside the Android Keystore (StrongBox when available,
 * otherwise TEE / Keystore), never included in backups, one per phone system.
 */
class InstallKey(private val context: Context) {
    private val mainHandler = Handler(Looper.getMainLooper())
    private val worker = Executors.newSingleThreadExecutor()
    private val validKeyId = Regex("^[A-Za-z0-9._-]{1,128}$")

    fun attach(messenger: BinaryMessenger) {
        MethodChannel(messenger, "org.neopbx.app/install_key").setMethodCallHandler(::onMethodCall)
    }

    fun dispose() {
        worker.shutdown()
    }

    private fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "ensureKey" -> {
                val keyId = call.argument<String>("keyId")
                if (keyId == null || !validKeyId.matches(keyId)) {
                    result.error("bad_arguments", "invalid keyId", null)
                    return
                }
                runAsync(result) { ensureKey(keyId) }
            }
            "sign" -> {
                val keyId = call.argument<String>("keyId")
                val message = call.argument<ByteArray>("message")
                if (keyId == null || !validKeyId.matches(keyId) || message == null) {
                    result.error("bad_arguments", "invalid keyId or message", null)
                    return
                }
                runAsync(result) { sign(keyId, message) }
            }
            "deleteKey" -> {
                val keyId = call.argument<String>("keyId")
                if (keyId == null || !validKeyId.matches(keyId)) {
                    result.error("bad_arguments", "invalid keyId", null)
                    return
                }
                runAsync(result) {
                    deleteKey(keyId)
                    null
                }
            }
            "hasKey" -> {
                val keyId = call.argument<String>("keyId")
                if (keyId == null || !validKeyId.matches(keyId)) {
                    result.error("bad_arguments", "invalid keyId", null)
                    return
                }
                runAsync(result) { hasKey(keyId) }
            }
            "installName" -> {
                val model = Build.MODEL?.trim().orEmpty()
                result.success(if (model.isEmpty()) "NeoPBX" else "NeoPBX on $model")
            }
            "lockDirectory" -> {
                runAsync(result) {
                    val dir = File(context.noBackupFilesDir, "neopbx_locks")
                    dir.mkdirs()
                    dir.absolutePath
                }
            }
            else -> result.notImplemented()
        }
    }

    private fun runAsync(result: MethodChannel.Result, block: () -> Any?) {
        worker.execute {
            try {
                val value = block()
                mainHandler.post { result.success(value) }
            } catch (e: KeyMissingException) {
                mainHandler.post { result.error("key_not_found", e.message, null) }
            } catch (e: KeyPermanentlyInvalidatedException) {
                mainHandler.post { result.error("key_not_found", e.message ?: "install key invalidated", null) }
            } catch (e: UnrecoverableKeyException) {
                mainHandler.post { result.error("key_not_found", e.message ?: "install key unrecoverable", null) }
            } catch (e: Exception) {
                mainHandler.post { result.error("keystore_error", e.message ?: "keystore failure", null) }
            }
        }
    }

    private fun aliasOf(keyId: String) = "org.neopbx.app.install.$keyId"

    private fun openStore(): KeyStore = KeyStore.getInstance("AndroidKeyStore").apply { load(null) }

    private fun hasKey(keyId: String): Boolean = openStore().containsAlias(aliasOf(keyId))

    private fun deleteKey(keyId: String) {
        val store = openStore()
        val alias = aliasOf(keyId)
        if (store.containsAlias(alias)) {
            store.deleteEntry(alias)
        }
    }

    private fun ensureKey(keyId: String): Map<String, Any> {
        val store = openStore()
        val alias = aliasOf(keyId)
        if (!store.containsAlias(alias)) {
            generateKey(alias)
        }
        val entry = store.getEntry(alias, null) as? KeyStore.PrivateKeyEntry
            ?: throw KeyMissingException("install key could not be loaded")
        val pub = entry.certificate.publicKey as? ECPublicKey
            ?: throw IllegalStateException("install key is not EC")
        val x = unsignedFixed32(pub.w.affineX)
        val y = unsignedFixed32(pub.w.affineY)
        return mapOf(
            "keyId" to keyId,
            "x" to x,
            "y" to y,
            "hardwareBacked" to isHardwareBacked(entry.privateKey),
        )
    }

    private fun generateKey(alias: String) {
        val hasStrongBox = context.packageManager.hasSystemFeature(PackageManager.FEATURE_STRONGBOX_KEYSTORE)
        if (hasStrongBox) {
            try {
                generateKeyWith(alias, strongBox = true)
                return
            } catch (_: StrongBoxUnavailableException) {
                // Fall back to standard TEE / AndroidKeyStore below.
            } catch (_: Exception) {
                // Some devices advertise StrongBox but refuse EC P-256 generation; fall back.
            }
        }
        generateKeyWith(alias, strongBox = false)
    }

    private fun generateKeyWith(alias: String, strongBox: Boolean) {
        val generator = KeyPairGenerator.getInstance(KeyProperties.KEY_ALGORITHM_EC, "AndroidKeyStore")
        val builder = KeyGenParameterSpec.Builder(alias, KeyProperties.PURPOSE_SIGN)
            .setAlgorithmParameterSpec(ECGenParameterSpec("secp256r1"))
            .setDigests(KeyProperties.DIGEST_SHA256)
        if (strongBox && Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            builder.setIsStrongBoxBacked(true)
        }
        generator.initialize(builder.build())
        generator.generateKeyPair()
    }

    private fun sign(keyId: String, message: ByteArray): ByteArray {
        val store = openStore()
        val alias = aliasOf(keyId)
        if (!store.containsAlias(alias)) {
            throw KeyMissingException("install key missing")
        }
        val entry = store.getEntry(alias, null) as? KeyStore.PrivateKeyEntry
            ?: throw KeyMissingException("install key unreadable")
        val signer = Signature.getInstance("SHA256withECDSA")
        signer.initSign(entry.privateKey)
        signer.update(message)
        return signer.sign()
    }

    private fun isHardwareBacked(privateKey: PrivateKey): Boolean {
        return try {
            val factory = KeyFactory.getInstance(privateKey.algorithm, "AndroidKeyStore")
            val info = factory.getKeySpec(privateKey, KeyInfo::class.java)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                info.securityLevel == KeyProperties.SECURITY_LEVEL_TRUSTED_ENVIRONMENT ||
                    info.securityLevel == KeyProperties.SECURITY_LEVEL_STRONGBOX
            } else {
                @Suppress("DEPRECATION")
                info.isInsideSecureHardware
            }
        } catch (_: Exception) {
            false
        }
    }

    private fun unsignedFixed32(value: BigInteger): ByteArray {
        val raw = value.toByteArray()
        val out = ByteArray(32)
        if (raw.size == 32) {
            System.arraycopy(raw, 0, out, 0, 32)
        } else if (raw.size == 33 && raw[0] == 0.toByte()) {
            System.arraycopy(raw, 1, out, 0, 32)
        } else if (raw.size < 32) {
            System.arraycopy(raw, 0, out, 32 - raw.size, raw.size)
        } else {
            throw IllegalStateException("P-256 coordinate out of range")
        }
        return out
    }

    private class KeyMissingException(message: String) : Exception(message)
}
