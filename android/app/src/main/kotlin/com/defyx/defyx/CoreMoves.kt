package de.unboundtech.defyxvpn

import android.Android
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

/**
 * The user's moves through the core's steps and configs, by the name of
 * their channel method. The core only starts a move, so each answers at
 * once whether it started: false when nothing is connected or it failed.
 */
internal object CoreMoves {
    private val moves: Map<String, () -> Boolean> = mapOf(
        "nextStep" to Android::nextStep,
        "previousStep" to Android::previousStep,
        "nextConfig" to Android::nextConfig,
        "previousConfig" to Android::previousConfig,
    )

    fun move(method: String, result: MethodChannel.Result) {
        val start = moves[method] ?: return result.notImplemented()
        CoroutineScope(Dispatchers.IO).launch {
            val started = try {
                start()
            } catch (e: Exception) {
                false
            }
            withContext(Dispatchers.Main) { result.success(started) }
        }
    }
}
