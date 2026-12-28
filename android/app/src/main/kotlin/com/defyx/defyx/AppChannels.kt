package de.unboundtech.defyxvpn

import android.content.Context
import io.flutter.plugin.common.BinaryMessenger

/** The app's small method channels, registered together by MainActivity. */
object AppChannels {
    fun register(context: Context, messenger: BinaryMessenger) {
        BatteryChannel.register(context, messenger)
        UpdateInstallChannel.register(context, messenger)
        NoticeText.register(messenger)
        AppBuildChannel.register(messenger)
    }
}
