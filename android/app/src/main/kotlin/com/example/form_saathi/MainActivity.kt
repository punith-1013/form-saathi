package com.example.form_saathi

import android.content.Intent
import android.net.Uri
import com.google.mlkit.vision.documentscanner.GmsDocumentScannerOptions
import com.google.mlkit.vision.documentscanner.GmsDocumentScanning
import com.google.mlkit.vision.documentscanner.GmsDocumentScanningResult
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var pendingDocumentScan: MethodChannel.Result? = null
    private val documentScanRequestCode = 0x4653

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "formsaathi/external_link"
        ).setMethodCallHandler { call, result ->
            if (call.method != "open") {
                result.notImplemented()
                return@setMethodCallHandler
            }

            val rawUrl = call.argument<String>("url")
            val uri = rawUrl?.let(Uri::parse)
            if (uri == null || uri.scheme != "https") {
                result.error("INVALID_URL", "Only HTTPS links are allowed.", null)
                return@setMethodCallHandler
            }

            try {
                startActivity(Intent(Intent.ACTION_VIEW, uri))
                result.success(true)
            } catch (error: Exception) {
                result.error("LINK_OPEN_FAILED", error.message, null)
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "formsaathi/document_scanner"
        ).setMethodCallHandler { call, result ->
            if (call.method != "scan") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            if (pendingDocumentScan != null) {
                result.error("SCAN_IN_PROGRESS", "A document scan is already open.", null)
                return@setMethodCallHandler
            }

            pendingDocumentScan = result
            val options = GmsDocumentScannerOptions.Builder()
                .setGalleryImportAllowed(true)
                .setPageLimit(5)
                .setResultFormats(GmsDocumentScannerOptions.RESULT_FORMAT_JPEG)
                .setScannerMode(GmsDocumentScannerOptions.SCANNER_MODE_FULL)
                .build()

            GmsDocumentScanning.getClient(options)
                .getStartScanIntent(this)
                .addOnSuccessListener { intentSender ->
                    try {
                        startIntentSenderForResult(
                            intentSender,
                            documentScanRequestCode,
                            null,
                            0,
                            0,
                            0
                        )
                    } catch (error: Exception) {
                        pendingDocumentScan?.error(
                            "SCANNER_START_FAILED",
                            error.message,
                            null
                        )
                        pendingDocumentScan = null
                    }
                }
                .addOnFailureListener { error ->
                    pendingDocumentScan?.error(
                        "SCANNER_UNAVAILABLE",
                        error.message,
                        null
                    )
                    pendingDocumentScan = null
                }
        }
    }

    @Deprecated("Deprecated in Android, retained for Google Play services scan result callback")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != documentScanRequestCode) return

        val callback = pendingDocumentScan
        pendingDocumentScan = null
        if (resultCode != RESULT_OK) {
            callback?.success(emptyList<ByteArray>())
            return
        }

        try {
            val scan = GmsDocumentScanningResult.fromActivityResultIntent(data)
            val pageBytes = scan?.pages.orEmpty().take(5).map { page ->
                contentResolver.openInputStream(page.imageUri)?.use { it.readBytes() }
                    ?: throw IllegalStateException("Could not read a scanned page.")
            }
            callback?.success(pageBytes)
        } catch (error: Exception) {
            callback?.error("SCAN_READ_FAILED", error.message, null)
        }
    }
}
