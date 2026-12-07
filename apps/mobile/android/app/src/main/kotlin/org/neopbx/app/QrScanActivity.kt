package org.neopbx.app

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Color
import android.os.Bundle
import android.view.Gravity
import android.view.ViewGroup
import android.widget.Button
import android.widget.FrameLayout
import androidx.activity.ComponentActivity
import androidx.activity.result.contract.ActivityResultContracts
import androidx.camera.core.CameraSelector
import androidx.camera.core.ImageAnalysis
import androidx.camera.core.ImageProxy
import androidx.camera.core.Preview
import androidx.camera.lifecycle.ProcessCameraProvider
import androidx.camera.view.PreviewView
import androidx.core.content.ContextCompat
import com.google.zxing.BarcodeFormat
import com.google.zxing.BinaryBitmap
import com.google.zxing.DecodeHintType
import com.google.zxing.MultiFormatReader
import com.google.zxing.NotFoundException
import com.google.zxing.PlanarYUVLuminanceSource
import com.google.zxing.common.HybridBinarizer
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicBoolean

/**
 * Minimal full-screen QR scanner backed by CameraX and ZXing. Requests the
 * CAMERA permission only when opened. Returns RESULT_OK with extra "value",
 * or RESULT_CANCELED (with extra "denied" = true or "unavailable" = true).
 */
class QrScanActivity : ComponentActivity() {
    private lateinit var previewView: PreviewView
    private val analysisExecutor = Executors.newSingleThreadExecutor()
    private val delivered = AtomicBoolean(false)
    private var cameraProvider: ProcessCameraProvider? = null

    private val reader = MultiFormatReader().apply {
        setHints(
            mapOf(
                DecodeHintType.POSSIBLE_FORMATS to listOf(BarcodeFormat.QR_CODE),
                DecodeHintType.TRY_HARDER to true,
            ),
        )
    }

    private val permissionLauncher = registerForActivityResult(
        ActivityResultContracts.RequestPermission(),
    ) { granted ->
        if (granted) {
            startCamera()
        } else {
            setResult(RESULT_CANCELED, Intent().putExtra(EXTRA_DENIED, true))
            finish()
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        val root = FrameLayout(this).apply {
            setBackgroundColor(Color.BLACK)
            fitsSystemWindows = true
        }
        previewView = PreviewView(this).apply {
            layoutParams = FrameLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.MATCH_PARENT,
            )
        }
        root.addView(previewView)

        val cancelButton = Button(this).apply {
            text = android.R.string.cancel.let { getString(it) }
            setOnClickListener {
                setResult(RESULT_CANCELED)
                finish()
            }
        }
        val margin = (16 * resources.displayMetrics.density).toInt()
        val buttonParams = FrameLayout.LayoutParams(
            ViewGroup.LayoutParams.WRAP_CONTENT,
            ViewGroup.LayoutParams.WRAP_CONTENT,
            Gravity.TOP or Gravity.END,
        ).apply {
            setMargins(margin, margin, margin, margin)
        }
        root.addView(cancelButton, buttonParams)
        setContentView(root)

        if (!packageManager.hasSystemFeature(PackageManager.FEATURE_CAMERA_ANY)) {
            setResult(RESULT_CANCELED, Intent().putExtra(EXTRA_UNAVAILABLE, true))
            finish()
            return
        }

        if (ContextCompat.checkSelfPermission(this, Manifest.permission.CAMERA) == PackageManager.PERMISSION_GRANTED) {
            startCamera()
        } else {
            permissionLauncher.launch(Manifest.permission.CAMERA)
        }
    }

    private fun startCamera() {
        val future = ProcessCameraProvider.getInstance(this)
        future.addListener(
            {
                try {
                    val provider = future.get()
                    cameraProvider = provider
                    val preview = Preview.Builder().build().also {
                        it.surfaceProvider = previewView.surfaceProvider
                    }
                    val analysis = ImageAnalysis.Builder()
                        .setBackpressureStrategy(ImageAnalysis.STRATEGY_KEEP_ONLY_LATEST)
                        .build()
                        .also {
                            it.setAnalyzer(analysisExecutor) { image -> analyzeFrame(image) }
                        }
                    provider.unbindAll()
                    provider.bindToLifecycle(this, CameraSelector.DEFAULT_BACK_CAMERA, preview, analysis)
                } catch (_: Exception) {
                    setResult(RESULT_CANCELED, Intent().putExtra(EXTRA_UNAVAILABLE, true))
                    finish()
                }
            },
            ContextCompat.getMainExecutor(this),
        )
    }

    private fun analyzeFrame(image: ImageProxy) {
        try {
            if (delivered.get()) return
            val plane = image.planes.firstOrNull() ?: return
            val width = image.width
            val height = image.height
            val buffer = plane.buffer
            val rowStride = plane.rowStride
            val pixelStride = plane.pixelStride
            val yBytes = ByteArray(width * height)
            if (pixelStride == 1 && rowStride == width) {
                buffer.get(yBytes)
            } else {
                val row = ByteArray(rowStride)
                for (r in 0 until height) {
                    val remaining = buffer.remaining()
                    val toRead = minOf(rowStride, remaining)
                    if (toRead <= 0) break
                    buffer.get(row, 0, toRead)
                    var src = 0
                    val dstOffset = r * width
                    for (c in 0 until width) {
                        if (src >= toRead) break
                        yBytes[dstOffset + c] = row[src]
                        src += pixelStride
                    }
                }
            }
            val source = PlanarYUVLuminanceSource(yBytes, width, height, 0, 0, width, height, false)
            val bitmap = BinaryBitmap(HybridBinarizer(source))
            val decoded = try {
                reader.decodeWithState(bitmap)
            } catch (_: NotFoundException) {
                null
            } finally {
                reader.reset()
            }
            val text = decoded?.text
            if (!text.isNullOrEmpty() && delivered.compareAndSet(false, true)) {
                runOnUiThread {
                    setResult(RESULT_OK, Intent().putExtra(EXTRA_VALUE, text))
                    finish()
                }
            }
        } finally {
            image.close()
        }
    }

    override fun onDestroy() {
        cameraProvider?.unbindAll()
        analysisExecutor.shutdown()
        super.onDestroy()
    }

    companion object {
        const val EXTRA_VALUE = "value"
        const val EXTRA_DENIED = "denied"
        const val EXTRA_UNAVAILABLE = "unavailable"
    }
}
