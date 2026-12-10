
package com.example.watsapp_status_sever

import android.content.ClipData
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.util.Log
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileNotFoundException
import java.io.IOException

class MainActivity : FlutterActivity() {

    companion object {
        private const val TAG = "WhatsAppShare"
        private const val CHANNEL =
            "com.example.watsapp_status_sever/whatsapp_targets"

        private val WHATSAPP_PACKAGES = listOf(
            "com.whatsapp",
            "com.whatsapp.w4b"
        )
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL
        ).setMethodCallHandler { call, result ->

            when (call.method) {
                "getInstalledWhatsAppPackages" -> {
                    try {
                        val installedPackages =
                            WHATSAPP_PACKAGES.filter(::isPackageInstalled)
                        Log.i(
                            TAG,
                            "Detected WhatsApp packages on SDK " +
                                "${Build.VERSION.SDK_INT}: $installedPackages"
                        )
                        result.success(installedPackages)
                    } catch (error: Exception) {
                        Log.e(
                            TAG,
                            "Could not detect WhatsApp packages on SDK " +
                                Build.VERSION.SDK_INT,
                            error
                        )
                        result.error(
                            "PACKAGE_CHECK_FAILED",
                            "Could not check installed WhatsApp apps.",
                            error.javaClass.simpleName
                        )
                    }
                }

                "shareFileToWhatsApp" -> {
                    shareFileToWhatsApp(call.arguments, result)
                }

                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    private fun isPackageInstalled(packageName: String): Boolean {
        if (packageName !in WHATSAPP_PACKAGES) return false

        return try {
            if (android.os.Build.VERSION.SDK_INT >=
                android.os.Build.VERSION_CODES.TIRAMISU
            ) {
                packageManager.getPackageInfo(
                    packageName,
                    PackageManager.PackageInfoFlags.of(0L)
                )
            } else {
                @Suppress("DEPRECATION")
                packageManager.getPackageInfo(packageName, 0)
            }

            true
        } catch (_: PackageManager.NameNotFoundException) {
            Log.i(
                TAG,
                "Package is not installed or visible: $packageName " +
                    "(SDK ${Build.VERSION.SDK_INT})"
            )
            false
        }
    }

    private fun shareFileToWhatsApp(
        arguments: Any?,
        result: MethodChannel.Result
    ) {
        val values = arguments as? Map<*, *>

        val targetPackage = values?.get("packageName") as? String
        val filePath = values?.get("filePath") as? String
        val mimeType = values?.get("mimeType") as? String

        Log.i(
            TAG,
            "Share request: package=$targetPackage, sdk=${Build.VERSION.SDK_INT}, " +
                "filePath=$filePath, mimeType=$mimeType"
        )

        if (targetPackage == null ||
            targetPackage !in WHATSAPP_PACKAGES
        ) {
            reportShareError(
                result,
                "UNSUPPORTED_PACKAGE",
                "Unsupported WhatsApp package.",
                targetPackage,
                filePath
            )
            return
        }

        if (filePath.isNullOrBlank() || mimeType.isNullOrBlank()) {
            reportShareError(
                result,
                "INVALID_ARGUMENT",
                "Media path and type are required.",
                targetPackage,
                filePath
            )
            return
        }

        if (!mimeType.startsWith("image/") &&
            !mimeType.startsWith("video/")
        ) {
            reportShareError(
                result,
                "INVALID_MEDIA",
                "Unsupported media type.",
                targetPackage,
                filePath
            )
            return
        }

        try {
            if (!isPackageInstalled(targetPackage)) {
                reportShareError(
                    result,
                    "APP_NOT_INSTALLED",
                    "The selected WhatsApp app is not installed or visible.",
                    targetPackage,
                    filePath
                )
                return
            }

            val requestedFile = File(filePath)
            val exists = requestedFile.exists()
            val isFile = requestedFile.isFile
            val sizeBytes = if (isFile) requestedFile.length() else 0L
            Log.i(
                TAG,
                "Share file: path=$filePath, exists=$exists, " +
                    "isFile=$isFile, sizeBytes=$sizeBytes"
            )

            if (!exists || !isFile) {
                reportShareError(
                    result,
                    "FILE_NOT_FOUND",
                    "The status image file was not found.",
                    targetPackage,
                    filePath
                )
                return
            }
            if (sizeBytes <= 0L) {
                reportShareError(
                    result,
                    "INVALID_FILE",
                    "The status image file is empty.",
                    targetPackage,
                    filePath
                )
                return
            }

            val file = requestedFile.canonicalFile
            val exportDirectory =
                File(cacheDir, "status_export").canonicalFile.path +
                    File.separator
            if (!file.path.startsWith(exportDirectory)) {
                reportShareError(
                    result,
                    "INVALID_FILE",
                    "The image is outside the app's share cache.",
                    targetPackage,
                    filePath
                )
                return
            }

            val authority =
                "${applicationContext.packageName}.whatsappfileprovider"

            val uri: Uri = FileProvider.getUriForFile(
                this,
                authority,
                file
            )
            Log.i(
                TAG,
                "Generated share URI: uri=$uri, authority=$authority, " +
                    "target=$targetPackage, mimeType=$mimeType"
            )

            val intent = Intent(Intent.ACTION_SEND).apply {
                type = mimeType
                setPackage(targetPackage)

                putExtra(Intent.EXTRA_STREAM, uri)

                clipData = ClipData.newUri(
                    contentResolver,
                    file.name,
                    uri
                )

                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }

            Log.i(
                TAG,
                "Launching ACTION_SEND for $targetPackage with " +
                    "FLAG_GRANT_READ_URI_PERMISSION and ClipData"
            )
            startActivity(intent)
            result.success(null)
            Log.i(TAG, "WhatsApp share activity launched for $targetPackage")

        } catch (error: android.content.ActivityNotFoundException) {
            reportShareError(
                result,
                "NO_HANDLER",
                "WhatsApp cannot receive this media.",
                targetPackage,
                filePath,
                error
            )

        } catch (error: SecurityException) {
            reportShareError(
                result,
                "SECURITY_ERROR",
                "Android denied access while sharing the image.",
                targetPackage,
                filePath,
                error
            )

        } catch (error: IllegalArgumentException) {
            reportShareError(
                result,
                "INVALID_FILE",
                "The image could not be prepared for sharing.",
                targetPackage,
                filePath,
                error
            )

        } catch (error: FileNotFoundException) {
            reportShareError(
                result,
                "FILE_NOT_FOUND",
                "The status image file could not be opened.",
                targetPackage,
                filePath,
                error
            )

        } catch (error: IOException) {
            reportShareError(
                result,
                "FILE_ERROR",
                "The status image file could not be accessed.",
                targetPackage,
                filePath,
                error
            )

        } catch (error: Exception) {
            reportShareError(
                result,
                "SHARE_FAILED",
                "Could not hand off the image to WhatsApp.",
                targetPackage,
                filePath,
                error
            )
        }
    }

    private fun reportShareError(
        result: MethodChannel.Result,
        code: String,
        message: String,
        targetPackage: String?,
        filePath: String?,
        error: Exception? = null
    ) {
        val diagnostic =
            "Share failed: code=$code, package=$targetPackage, " +
                "sdk=${Build.VERSION.SDK_INT}, filePath=$filePath"
        if (error == null) {
            Log.e(TAG, diagnostic)
        } else {
            Log.e(TAG, diagnostic, error)
        }
        result.error(code, message, error?.javaClass?.simpleName)
    }
}
