package de.unboundtech.defyxvpn

import android.Android
import java.lang.reflect.Method

/** The user's Like or Dislike of the connection in use, for the core. */
internal object CoreRating {
    /** Looked up by name: a core older than ratings doesn't have it. */
    private val rateConnection: Method? =
        Android::class.java.methods.find { it.name == "rateConnection" }

    /** Whether the core took it: false when nothing is connected or it is too old. */
    fun rate(good: Boolean): Boolean = rateConnection?.invoke(null, good) == true
}
