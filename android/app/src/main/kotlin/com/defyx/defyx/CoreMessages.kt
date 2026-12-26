package de.unboundtech.defyxvpn

import android.Android
import android.ProgressListener
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.launch

/** Takes the core's messages, on whichever thread they come. */
internal fun interface CoreMessageListener {
    fun take(message: String)
}

/**
 * The core's progress messages. The core has one listener for the whole
 * process, this one: it passes every message on to Flutter while there is
 * one, and the messages about the connection to [connection] and then to the
 * VPN service, which runs on when the app is closed.
 */
internal object CoreMessages : ProgressListener {
    // One message at a time and in order, off the core's threads: it waits
    // for its listener.
    @OptIn(ExperimentalCoroutinesApi::class)
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.IO.limitedParallelism(1))

    val connection = CurrentConnection()

    @Volatile private var app: CoreMessageListener? = null
    @Volatile private var service: CoreMessageListener? = null

    /** Whether Flutter takes the messages. */
    val hasApp: Boolean
        get() = app != null

    /** [listener] is the app's now; one that closed before leaves the next one's place alone. */
    fun openApp(listener: CoreMessageListener) {
        app = listener
        Android.setProgressListener(this)
    }

    fun closeApp(listener: CoreMessageListener) {
        if (app === listener) app = null
    }

    fun startService(listener: CoreMessageListener) {
        service = listener
    }

    fun stopService(listener: CoreMessageListener) {
        if (service === listener) service = null
    }

    override fun onProgress(msg: String?) {
        val message = msg ?: return
        app?.take(message)
        if (!message.startsWith("Data: ")) return
        scope.launch {
            try {
                connection.take(message)
                service?.take(message)
            } catch (e: Exception) {
                CrashReports.recordNonFatal("core message in the service", e)
            }
        }
    }
}
