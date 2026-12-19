package de.unboundtech.defyxvpn

import android.content.Context
import android.os.BatteryManager
import android.os.PowerManager
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMethodCodec

/**
 * The battery for the app, off the main thread: BatteryManager and
 * PowerManager ask a system service over binder, which can block for seconds
 * (battery_plus ran it on the main thread: ANR).
 * - `level`: the charge in percent, -1 when unknown (AnimationService).
 * - `powerSaving`: whether battery saver is on (DeviceState, for the core).
 */
object BatteryChannel {
    private const val NAME = "com.defyx.battery"

    fun register(context: Context, messenger: BinaryMessenger) {
        MethodChannel(
                        messenger,
                        NAME,
                        StandardMethodCodec.INSTANCE,
                        messenger.makeBackgroundTaskQueue()
                )
                .setMethodCallHandler { call, result ->
                    when (call.method) {
                        "level" -> result.success(level(context))
                        "powerSaving" -> result.success(powerSaving(context))
                        else -> result.notImplemented()
                    }
                }
    }

    private fun level(context: Context): Int {
        val level =
                try {
                    (context.getSystemService(Context.BATTERY_SERVICE) as BatteryManager)
                            .getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY)
                } catch (e: Exception) {
                    -1
                }
        return if (level in 0..100) level else -1
    }

    private fun powerSaving(context: Context): Boolean =
            try {
                (context.getSystemService(Context.POWER_SERVICE) as PowerManager).isPowerSaveMode
            } catch (e: Exception) {
                false
            }
}
