package de.unboundtech.defyxvpn

import java.io.Closeable
import java.util.concurrent.atomic.AtomicReference

/**
 * The open VPN interface, which exactly one caller gets to close.
 *
 * Two threads can release the tunnel at the same moment: a disconnect on a
 * worker, and Android destroying the service on the main thread. Up to
 * Android 11, closing one ParcelFileDescriptor from both closes its
 * descriptor twice, and Android 11 ends the process for that. Whoever takes
 * the interface out of here closes it; the other one finds nothing.
 */
internal class TunnelHandle<T : Closeable> {
    private val current = AtomicReference<T?>()

    val isOpen: Boolean
        get() = current.get() != null

    /** Makes [next] the open interface. The one before it is the caller's to close. */
    fun replace(next: T?): T? = current.getAndSet(next)

    /** Closes the open interface, if there still is one. */
    fun close() = replace(null).closeQuietly()
}

internal fun Closeable?.closeQuietly() {
    try {
        this?.close()
    } catch (_: Exception) {}
}
