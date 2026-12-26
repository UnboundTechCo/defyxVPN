package de.unboundtech.defyxvpn

import androidx.lifecycle.DefaultLifecycleObserver
import androidx.lifecycle.LifecycleOwner
import java.util.concurrent.atomic.AtomicInteger

/** Whether MainActivity is on the screen, so the user sees what the app says. */
internal object AppInFront : DefaultLifecycleObserver {
    // An activity taking another's place starts before that one stops.
    private val started = AtomicInteger()

    val isTrue: Boolean
        get() = started.get() > 0

    override fun onStart(owner: LifecycleOwner) {
        started.incrementAndGet()
    }

    override fun onStop(owner: LifecycleOwner) {
        started.decrementAndGet()
    }
}
