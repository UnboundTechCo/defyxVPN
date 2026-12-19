package de.unboundtech.defyxvpn

import android.util.Log
import com.google.firebase.crashlytics.CustomKeysAndValues
import com.google.firebase.crashlytics.FirebaseCrashlytics

/**
 * Crash reports that need the native side: what happens while no Flutter UI
 * is attached (the VPN service keeps running without it). Native crashes
 * are Crashlytics' NDK library's (see build.gradle.kts).
 *
 * Crashlytics only sends while sharing is on: by default, or in the EU,
 * EEA, UK and Switzerland once the user agrees (TelemetryConsent sets its
 * collection flag). Crashes are recorded either way and deleted at
 * start-up while it's off. Non-fatals are recorded only while it's on, as
 * on the Dart side.
 */
object CrashReports {
    private const val TAG = "CrashReports"

    @Volatile private var started = false

    /** Forwards a recovered Go panic to Dart for the in-app log, if a UI is attached. */
    @Volatile var panicForwarder: ((Map<String, Any>) -> Unit)? = null

    /** Once per process, from the activity or the service, whichever starts first. */
    fun onProcessStart() {
        if (started) return
        started = true
        registerGoPanicCallback()
    }

    /** An error the app survived but that breaks something, while sharing is on. */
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
                            recordGoPanic(stackTrace)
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

    private fun recordGoPanic(stackTrace: String) {
        try {
            val crashlytics = FirebaseCrashlytics.getInstance()
            if (!crashlytics.isCrashlyticsCollectionEnabled) return
            val keys = CustomKeysAndValues.Builder()
                .putString("crash_component", "dxcore")
                .putString("dxcore_version", BuildConfig.DXCORE_VERSION)
                .build()
            crashlytics.recordException(GoPanic.from(stackTrace), keys)
        } catch (_: Exception) {
            Log.w(TAG, "Failed to record a DXcore panic")
        }
    }
}

/**
 * A recovered Go panic, with the Go frames as its stack trace, so
 * Crashlytics groups each panic site as its own issue. Mirrors GoTrace in
 * lib/core/telemetry/crash/go_crash.dart.
 */
class GoPanic private constructor(message: String) : RuntimeException(message) {
    override fun fillInStackTrace(): Throwable = this

    companion object {
        private val fileLine = Regex(
            """^\t(.+?):(\d+)(?: \+0x[0-9a-f]+)?(?: fp=0x[0-9a-f]+ sp=0x[0-9a-f]+ pc=0x[0-9a-f]+)?$"""
        )
        private val args = Regex("""\([^()]*\)$""")
        private val memberName = Regex("""[A-Za-z_$<][A-Za-z0-9_.$<>*()\[\]-]{0,119}""")
        private val fileName = Regex("""[A-Za-z0-9_-][A-Za-z0-9_.-]{0,100}\.go""")

        fun from(goStack: String): GoPanic {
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
                                        location.groupValues[2].toIntOrNull() ?: 0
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

            return GoPanic("Go panic recovered").apply {
                stackTrace =
                        shown
                                .mapNotNull { (function, file, line) ->
                                    // `common.(*AppState).Stop` -> class
                                    // `common.(*AppState)`, method `Stop`.
                                    val member = function.substringAfterLast('/')
                                    val base = file.substringAfterLast('/').substringAfterLast('\\')
                                    if (!memberName.matches(member) || !fileName.matches(base) ||
                                        line !in 1..1_000_000) return@mapNotNull null
                                    val dot = member.lastIndexOf('.')
                                    StackTraceElement(
                                            if (dot > 0) member.substring(0, dot) else "go",
                                            if (dot > 0) member.substring(dot + 1) else member,
                                            base,
                                            line
                                    )
                                }
                                .take(32)
                                .toTypedArray()
            }
        }
    }
}
