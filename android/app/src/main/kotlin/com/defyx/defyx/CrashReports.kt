package de.unboundtech.defyxvpn

import android.app.ActivityManager
import android.app.ApplicationExitInfo
import android.content.Context
import android.os.Build
import android.util.Log
import com.google.firebase.crashlytics.FirebaseCrashlytics

/**
 * Crash reports that need the native side: what happens while no Flutter UI
 * is attached (the VPN service keeps running without it), and what the
 * process dies of where neither Dart nor Crashlytics' Java handler sees it.
 *
 * Crashlytics only sends with the user's consent (TelemetryConsent sets its
 * collection flag). Crashes are recorded either way: like the uncaught ones,
 * they stay on the device until the user decides. Non-fatals are recorded
 * only with consent, as on the Dart side.
 */
object CrashReports {
    private const val TAG = "CrashReports"
    private const val PREFS = "defyx_crash_reports"
    private const val LAST_EXIT_KEY = "last_native_exit_reported_at"
    private const val FIRST_RUN_WINDOW_MS = 7L * 24 * 60 * 60 * 1000

    @Volatile private var started = false

    /** Forwards a recovered Go panic to Dart for the in-app log, if a UI is attached. */
    @Volatile var panicForwarder: ((Map<String, Any>) -> Unit)? = null

    /** Once per process, from the activity or the service, whichever starts first. */
    fun onProcessStart(context: Context) {
        if (started) return
        started = true
        registerGoPanicCallback()
        reportNativeCrashesOfEarlierRuns(context.applicationContext)
    }

    /** An error the app survived but that breaks something, with consent. */
    fun recordNonFatal(where: String, error: Throwable) {
        Log.w(TAG, "$where: ${error.message}", error)
        try {
            val crashlytics = FirebaseCrashlytics.getInstance()
            if (!crashlytics.isCrashlyticsCollectionEnabled) return
            crashlytics.log("Non-fatal in $where")
            crashlytics.recordException(error)
        } catch (e: Exception) {
            Log.w(TAG, "Failed to record a non-fatal", e)
        }
    }

    // DXcore recovers panics in its exported functions and reports them
    // here. Registered for the process, not for the Flutter UI: a panic while
    // the UI is gone was lost when this went through Dart only.
    private fun registerGoPanicCallback() {
        try {
            android.Android.setCrashCallback(
                    object : android.CrashListener {
                        override fun onCrash(
                                functionName: String,
                                errorMessage: String,
                                stackTrace: String
                        ) {
                            recordNonFatal(
                                    "DXcore $functionName",
                                    GoPanic.from(
                                            "Go panic in $functionName: $errorMessage",
                                            stackTrace
                                    )
                            )
                            panicForwarder?.invoke(
                                    mapOf(
                                            "functionName" to functionName,
                                            "errorMessage" to errorMessage,
                                            "stackTrace" to stackTrace,
                                            "platform" to "android",
                                            "recorded" to true,
                                    )
                            )
                        }
                    }
            )
        } catch (e: Throwable) {
            Log.w(TAG, "Failed to register the DXcore crash callback", e)
        }
    }

    // A native crash (a signal in the Flutter engine, a plugin or the core's
    // non-Go code) kills the process before anything can report it, and
    // Crashlytics without its NDK library doesn't see it. Android keeps a
    // record of how earlier processes ended (Android 11+); each native
    // crash is reported once, on the next start.
    private fun reportNativeCrashesOfEarlierRuns(context: Context) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) return
        try {
            val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            val now = System.currentTimeMillis()
            val since = prefs.getLong(LAST_EXIT_KEY, now - FIRST_RUN_WINDOW_MS)
            val activityManager =
                    context.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
            val crashes =
                    activityManager
                            .getHistoricalProcessExitReasons(context.packageName, 0, 16)
                            .filter {
                                it.reason == ApplicationExitInfo.REASON_CRASH_NATIVE &&
                                        it.timestamp > since
                            }
                            .sortedBy { it.timestamp }
            if (crashes.isEmpty()) return

            val crashlytics = FirebaseCrashlytics.getInstance()
            for (exit in crashes) {
                crashlytics.log(
                        "Earlier run ended in a native crash at ${exit.timestamp}: " +
                                "process=${exit.processName} importance=${exit.importance} " +
                                "pss=${exit.pss}kB rss=${exit.rss}kB " +
                                "description=${exit.description ?: "-"}"
                )
                crashlytics.recordException(
                        NativeCrash(
                                "Native crash in an earlier run" +
                                        (exit.description?.let { ": $it" } ?: "") +
                                        " (signal ${exit.status})"
                        )
                )
            }
            prefs.edit().putLong(LAST_EXIT_KEY, crashes.last().timestamp).apply()
        } catch (e: Exception) {
            Log.w(TAG, "Failed to read earlier process exits", e)
        }
    }
}

/** A native crash of an earlier process, from ApplicationExitInfo. */
class NativeCrash(message: String) : RuntimeException(message) {
    // Android gives no frames; ours (this reporter) would only mislead.
    override fun fillInStackTrace(): Throwable = this
}

/**
 * A recovered Go panic, with the Go frames as its stack trace, so
 * Crashlytics groups each panic site as its own issue. Mirrors GoTrace in
 * lib/shared/services/go_crash.dart.
 */
class GoPanic private constructor(message: String) : RuntimeException(message) {
    override fun fillInStackTrace(): Throwable = this

    companion object {
        private val fileLine = Regex("""^\t(.+):(\d+)(?: \+0x[0-9a-f]+)?$""")
        private val args = Regex("""\([^()]*\)$""")

        fun from(message: String, goStack: String): GoPanic {
            val lines = goStack.lines().map { it.trimEnd() }
            val frames = mutableListOf<Triple<String, String, Int>>()
            val start = lines.indexOfFirst { it.startsWith("goroutine ") }
            if (start >= 0) {
                var i = start + 1
                while (i + 1 < lines.size) {
                    val call = lines[i]
                    if (call.isEmpty()) break
                    val location = fileLine.find(lines[i + 1])
                    if (!call.startsWith("\t") && location != null) {
                        val function =
                                call.removePrefix("created by ")
                                        .replace(Regex(""" in goroutine \d+$"""), "")
                                        .replace(args, "")
                        frames.add(
                                Triple(
                                        function,
                                        location.groupValues[1],
                                        location.groupValues[2].toInt()
                                )
                        )
                        i += 2
                    } else {
                        i++
                    }
                }
            }

            // Culprit first: what called panic() (debug.Stack() starts in
            // the recovery code).
            val culprit = frames.indexOfFirst { it.first == "panic" } + 1
            val shown =
                    if (culprit in 1 until frames.size) frames.subList(culprit, frames.size)
                    else frames

            return GoPanic(message).apply {
                stackTrace =
                        shown
                                .map { (function, file, line) ->
                                    // `common.(*AppState).Stop` -> class
                                    // `common.(*AppState)`, method `Stop`.
                                    val member = function.substringAfterLast('/')
                                    val dot = member.lastIndexOf('.')
                                    StackTraceElement(
                                            if (dot > 0) member.substring(0, dot) else "go",
                                            if (dot > 0) member.substring(dot + 1) else member,
                                            file,
                                            line
                                    )
                                }
                                .toTypedArray()
            }
        }
    }
}
