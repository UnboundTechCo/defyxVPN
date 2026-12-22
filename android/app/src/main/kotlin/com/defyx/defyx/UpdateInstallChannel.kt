package de.unboundtech.defyxvpn

import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import androidx.core.content.FileProvider
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File

/**
 * Opens Android's package installer on an update APK the app downloaded and
 * verified (AndroidApkInstaller in Dart). Only the GitHub APK build declares
 * REQUEST_INSTALL_PACKAGES and the FileProvider (src/sideload, `-P
 * sideload=true`); in the Play build this answers "failed".
 * - `installApk(path)`: "started", "needsPermission" (the "install unknown
 *   apps" page was opened) or "failed".
 */
object UpdateInstallChannel {
    private const val NAME = "com.defyx.update"
    private const val APK_TYPE = "application/vnd.android.package-archive"

    fun register(context: Context, messenger: BinaryMessenger) {
        MethodChannel(messenger, NAME).setMethodCallHandler { call, result ->
            when (call.method) {
                "installApk" -> result.success(installApk(context, call.argument<String>("path")))
                else -> result.notImplemented()
            }
        }
    }

    private fun installApk(context: Context, path: String?): String {
        if (path == null) return "failed"
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
                        !context.packageManager.canRequestPackageInstalls()
        ) {
            return try {
                context.startActivity(
                        Intent(
                                        Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                                        Uri.parse("package:${context.packageName}")
                                )
                                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                )
                "needsPermission"
            } catch (e: Exception) {
                "failed"
            }
        }
        return try {
            val uri =
                    FileProvider.getUriForFile(
                            context,
                            "${context.packageName}.updates",
                            File(path)
                    )
            context.startActivity(
                    Intent(Intent.ACTION_VIEW)
                            .setDataAndType(uri, APK_TYPE)
                            .addFlags(
                                    Intent.FLAG_GRANT_READ_URI_PERMISSION or
                                            Intent.FLAG_ACTIVITY_NEW_TASK
                            )
            )
            "started"
        } catch (e: Exception) {
            "failed"
        }
    }
}
