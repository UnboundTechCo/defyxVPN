package de.unboundtech.defyxvpn

import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * The words of the VPN's notification. Flutter has them in the app's
 * language and sends them by [key] (VpnNoticeTexts); until then they are
 * English. They are kept for as long as the process, as the tunnel is.
 */
internal enum class NoticeText(private val key: String, private val english: String) {
    CONNECTING("connecting", "Connecting…"),
    CONNECTED("connected", "Connected by {method}"),
    FAILED("failed", "Connection failed"),
    NOTHING_CONNECTED("nothingConnected", "No config connected. Open Defyx to try again."),
    SLOW("slow", "This connection is slow. Try the next config for a faster one."),
    FAILING("failing", "You're connected, but your apps get no answers. Try the next config."),
    DEAD("dead", "This connection stopped working. Try the next config."),
    SLOW_ALONE("slowAlone", "This connection is slow. Connecting again may help."),
    FAILING_ALONE("failingAlone", "You're connected, but your apps get no answers. Connecting again may help."),
    DEAD_ALONE("deadAlone", "This connection stopped working. Connect again."),
    NEXT_CONFIG("nextConfig", "Next config"),
    CONNECT_AGAIN("connectAgain", "Connect again"),
    DISCONNECT("disconnect", "Disconnect"),
    ALERTS("alerts", "Connection problems");

    val text: String
        get() = translated[key] ?: english

    companion object {
        private const val CHANNEL = "com.defyx.vpn_notice"

        @Volatile
        private var translated = emptyMap<String, String>()

        /** What to say of a bad connection, with another config to move to or not. */
        fun of(bad: ConnectionQuality, canMove: Boolean) = when (bad) {
            ConnectionQuality.DEAD -> if (canMove) DEAD else DEAD_ALONE
            ConnectionQuality.FAILING -> if (canMove) FAILING else FAILING_ALONE
            else -> if (canMove) SLOW else SLOW_ALONE
        }

        fun register(messenger: BinaryMessenger) {
            MethodChannel(messenger, CHANNEL).setMethodCallHandler { call, result ->
                if (call.method == "setTexts") {
                    translated = call.arguments<Map<String, String>>().orEmpty()
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
        }
    }
}
