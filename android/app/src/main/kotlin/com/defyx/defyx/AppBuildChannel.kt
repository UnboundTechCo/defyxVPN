package de.unboundtech.defyxvpn

import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * `number`: the build number of pubspec.yaml, for stories meant for some
 * builds only. The version code can be higher: the TV bundle adds
 * `tvVersionCodeOffset`, and Flutter adds 1000 per processor type to the
 * APKs made with `--split-per-abi`.
 */
object AppBuildChannel {
    private const val NAME = "com.defyx.app_build"

    fun register(messenger: BinaryMessenger) {
        MethodChannel(messenger, NAME).setMethodCallHandler { call, result ->
            when (call.method) {
                "number" -> result.success(BuildConfig.BUILD_NUMBER)
                else -> result.notImplemented()
            }
        }
    }
}
