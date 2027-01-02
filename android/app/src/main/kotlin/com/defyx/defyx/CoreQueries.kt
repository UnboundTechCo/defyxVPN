package de.unboundtech.defyxvpn

import android.Android
import android.content.Context
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

/**
 * The core's answers about the connection for the Flutter side: the exit
 * country, the security report, the data that went through, and whether it
 * took the user's rating. Each is asked off the main thread and answered on
 * it; a failure gives its "don't know" answer. MainActivity passes on every
 * call it doesn't know itself, so a new question is named only here.
 */
internal object CoreQueries {
    /** The security report with nothing measured. */
    private const val UNMEASURED_REPORT =
        "{\"dnsActive\":null,\"noDnsLeaks\":null,\"locationHidden\":null,\"ipHidden\":null}"

    fun take(call: MethodCall, context: Context, result: MethodChannel.Result) {
        when (call.method) {
            "getFlag" -> answer(result, "xx") { DefyxVpnService.getInstance().getFlag() }
            // JSON booleans, each null when the core didn't measure it.
            "getSecurityReport" -> answer(result, UNMEASURED_REPORT) { Android.securityReport() }
            "getDataUse" -> answer(result, "") { DataUse.tell(context) }
            "getLiveDataUse" -> answer(result, "") { DataUse.count().orEmpty() }
            "rateConnection" -> {
                val good = call.argument<String>("good") == "true"
                answer(result, false) { CoreRating.rate(good) }
            }
            else -> result.notImplemented()
        }
    }

    private fun <T> answer(result: MethodChannel.Result, fallback: T, query: () -> T) {
        CoroutineScope(Dispatchers.IO).launch {
            val answer = try {
                query()
            } catch (e: Exception) {
                fallback
            }
            withContext(Dispatchers.Main) { result.success(answer) }
        }
    }
}
