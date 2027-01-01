package de.unboundtech.defyxvpn

import android.Android
import android.content.Context
import android.content.SharedPreferences
import java.lang.reflect.Method
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch

/**
 * How much data went through, as the core counts it, for the app's Insights.
 *
 * The core counts from the start of its process, and Android may end that
 * once the app is closed and the connection was ended from its notification
 * or tile. So from the app's first question on, the count is also kept on
 * the device, while connected and at the end of a connection.
 */
internal object DataUse {
    private const val PREFS = "defyx_data_use"
    private const val KEY = "runs"
    private const val KEEP_EVERY_MS = 5 * 60_000L

    /** Looked up by name: a core too old to count doesn't have it. */
    private val dataUse: Method? = Android::class.java.methods.find { it.name == "dataUse" }

    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.IO)
    private var keeping: Job? = null
    private var prefs: SharedPreferences? = null
    private var runs = DataUseRuns(emptyList())

    /** The runs of the core as a JSON list, the running one last; empty when it doesn't count. */
    fun tell(context: Context): String {
        val running = count() ?: return ""
        follow(context)
        return runs.tell(running, System.currentTimeMillis()).also { keep() }
    }

    @Synchronized
    private fun follow(context: Context) {
        if (prefs != null) return
        val kept = context.applicationContext.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        runs = DataUseRuns(kept.getString(KEY, null)?.lines().orEmpty())
        prefs = kept
        DefyxVpnService.addStatusObserver(::onStatus)
    }

    @Synchronized
    private fun onStatus(status: String) {
        if (status != "connected" && status != "disconnected") return
        keeping?.cancel()
        keeping = scope.launch {
            keep()
            while (status == "connected") {
                delay(KEEP_EVERY_MS)
                keep()
            }
        }
    }

    private fun keep() {
        val lines = runs.keep(count() ?: return, System.currentTimeMillis())
        prefs?.edit()?.putString(KEY, lines.joinToString("\n"))?.apply()
    }

    /** The running sums as the core has them now, null when it doesn't count. */
    fun count(): String? = (dataUse?.invoke(null) as? String)?.takeIf { it.isNotEmpty() }
}
