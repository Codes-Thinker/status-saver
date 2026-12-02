package com.example.watsapp_status_sever

import android.content.ClipData
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    companion object {
        private const val CHANNEL = "com.example.watsapp_status_sever/whatsapp_targets"
        private val WHATSAPP_PACKAGES = listOf("com.whatsapp", "com.whatsapp.w4b")
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getInstalledWhatsAppPackages" -> {
                        result.success(WHATSAPP_PACKAGES.filter(::isPackageInstalled))
                    }
                    "shareFileToWhatsApp" -> shareFileToWhatsApp(call.arguments, result)
                    else -> result.notImplemented()
                }
            }
    }

    private fun isPackageInstalled(packageName: String): Boolean {
        if (packageName !in WHATSAPP_PACKAGES) return false
        return try {
            if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.TIRAMISU) {
                packageManager.getPackageInfo(
                    packageName,
                    PackageManager.PackageInfoFlags.of(0L),
                )
            } else {
                @Suppress("DEPRECATION")
                packageManager.getPackageInfo(packageName, 0)
            }
            true
        } catch (_: PackageManager.NameNotFoundException) {
            false
        }
    }

    private fun shareFileToWhatsApp(arguments: Any?, result: MethodChannel.Result) {
        val values = arguments as? Map<*, *>
        val targetPackage = values?.get("packageName") as? String
        val filePath = values?.get("filePath") as? String
        val mimeType = values?.get("mimeType") as? String

        if (targetPackage == null || targetPackage !in WHATSAPP_PACKAGES) {
            result.error("UNSUPPORTED_PACKAGE", "Unsupported WhatsApp package.", null)
            return
        }
        if (filePath.isNullOrBlank() || mimeType.isNullOrBlank()) {
            result.error("INVALID_ARGUMENT", "Media path and type are required.", null)
            return
        }
        if (!mimeType.startsWith("image/") && !mimeType.startsWith("video/")) {
            result.error("INVALID_MEDIA", "Unsupported media type.", null)
            return
        }
        if (!isPackageInstalled(targetPackage)) {
            result.error("APP_NOT_INSTALLED", "Selected WhatsApp app is not installed.", null)
            return
        }

        try {
            val file = File(filePath).canonicalFile
            val exportDirectory = File(cacheDir, "status_export").canonicalPath +
                File.separator
            if (!file.exists() || !file.canonicalPath.startsWith(exportDirectory)) {
                result.error("FILE_NOT_FOUND", "Status image is not available.", null)
                return
            }

            val authority = "${applicationContext.packageName}.whatsappfileprovider"
            val uri: Uri = FileProvider.getUriForFile(this, authority, file)
            val intent = Intent(Intent.ACTION_SEND).apply {
                type = mimeType
                setPackage(targetPackage)
                putExtra(Intent.EXTRA_STREAM, uri)
                clipData = ClipData.newUri(contentResolver, file.name, uri)
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }
            if (intent.resolveActivity(packageManager) == null) {
                result.error("NO_HANDLER", "WhatsApp cannot receive this media.", null)
                return
            }

            startActivity(intent)
            result.success(null)
        } catch (_: android.content.ActivityNotFoundException) {
            result.error("NO_HANDLER", "WhatsApp cannot receive this media.", null)
        } catch (error: SecurityException) {
            result.error("SECURITY_ERROR", error.message, null)
        } catch (error: IllegalArgumentException) {
            result.error("INVALID_FILE", error.message, null)
        } catch (error: java.io.IOException) {
            result.error("FILE_ERROR", error.message, null)
        }
    }
}
