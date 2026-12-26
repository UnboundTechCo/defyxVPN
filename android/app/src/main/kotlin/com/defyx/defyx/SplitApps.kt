package de.unboundtech.defyxvpn

import android.content.Context
import android.content.pm.PackageManager
import android.net.VpnService
import android.os.Build
import org.json.JSONArray

/** The user's split tunneling, as Flutter sends it and the core reads it. */
class SplitTunnel(val mode: String = "off", val rules: String = "[]", val apps: String = "[]")

/** Which apps the tunnel takes: split tunneling by app. */
internal object SplitApps {
    /**
     * Applies the user's choice to [builder]. [mode] is "only" (just the
     * apps in [apps] use the tunnel), "exclude" (all but them) or "off";
     * [apps] is a JSON array of package names.
     */
    fun apply(builder: VpnService.Builder, context: Context, mode: String, apps: String) {
        val ownPackage = context.packageName
        val packages =
                try {
                    val array = JSONArray(apps)
                    (0 until array.length())
                            .map { array.optString(it) }
                            .filter {
                                it.isNotEmpty() && it != ownPackage && isInstalled(context, it)
                            }
                            .distinct()
                } catch (_: Exception) {
                    emptyList()
                }

        if (mode == "only" && packages.isNotEmpty()) {
            for (app in packages) {
                try {
                    builder.addAllowedApplication(app)
                } catch (_: Exception) {}
            }
            return
        }

        // The core runs in this app and dials its servers without protect(),
        // so its own traffic must stay outside the tunnel or it would loop
        // back into itself. The app's other traffic is sent to the core's
        // proxy instead, see AppProxy and AppTraffic.
        try {
            builder.addDisallowedApplication(ownPackage)
        } catch (_: Exception) {}

        if (mode == "exclude") {
            for (app in packages) {
                try {
                    builder.addDisallowedApplication(app)
                } catch (_: Exception) {}
            }
        }
    }

    private fun isInstalled(context: Context, packageName: String): Boolean =
            try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    context.packageManager.getApplicationInfo(
                            packageName,
                            PackageManager.ApplicationInfoFlags.of(0)
                    )
                } else {
                    @Suppress("DEPRECATION")
                    context.packageManager.getApplicationInfo(packageName, 0)
                }
                true
            } catch (_: PackageManager.NameNotFoundException) {
                false
            }
}
