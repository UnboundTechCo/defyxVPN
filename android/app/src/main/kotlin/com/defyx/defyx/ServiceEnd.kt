package de.unboundtech.defyxvpn

/**
 * What the log says once Android destroyed the VPN service. The app takes
 * [UNASKED] as the end of its connection: another VPN took over, say, or the
 * user took the permission away in Android's settings. When the app asked for
 * the end itself it has its answer by then. The same message would stop the
 * connection the user started meanwhile, or hide that one failed.
 */
internal class ServiceEnd {
    @Volatile private var asked = false

    /** The app asked for the end and gets an answer of its own. */
    fun appAsked() {
        asked = true
    }

    /** A tunnel opens: from now on its end is news. */
    fun opening() {
        asked = false
    }

    val message: String
        get() = if (asked) ASKED else UNASKED

    companion object {
        /** Acted on in Dart (VpnEventHandler) and kept by ProgressStreamHandler. */
        const val UNASKED = "VPN Service Destroyed"
        const val ASKED = "VPN service ended, as the app asked"
    }
}
