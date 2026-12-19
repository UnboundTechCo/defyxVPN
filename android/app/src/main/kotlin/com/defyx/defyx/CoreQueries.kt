package de.unboundtech.defyxvpn

import android.Android
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

/**
 * The core's answers about the connection for the Flutter side: the exit
 * country and the security report. Each is asked off the main thread and
 * answered on it; a failure gives its "don't know" answer.
 */
internal object CoreQueries {
    /** The security report with nothing measured. */
    private const val UNMEASURED_REPORT =
        "{\"dnsActive\":null,\"noDnsLeaks\":null,\"locationHidden\":null,\"ipHidden\":null}"

    fun getFlag(result: MethodChannel.Result) =
        answer(result, "xx") { DefyxVpnService.getInstance().getFlag() }

    /** JSON booleans, each null when the core didn't measure it. */
    fun getSecurityReport(result: MethodChannel.Result) =
        answer(result, UNMEASURED_REPORT) { Android.securityReport() }

    private fun answer(result: MethodChannel.Result, fallback: String, query: () -> String) {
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
