package de.unboundtech.defyxvpn

/**
 * Whether a finding should pop up on the screen, or only change what the
 * notification says: it does each time the connection gets worse. One that
 * recovers and gets as bad as before pops up again only [AGAIN_AFTER_MS]
 * after the last time, so an unsteady connection doesn't keep doing it.
 */
internal class QualityAlerts(private val now: () -> Long) {
    private var last = ConnectionQuality.UNKNOWN

    // The worst the user was told of this connection, and when.
    private var told = ConnectionQuality.UNKNOWN
    private var toldAt = 0L

    fun take(quality: ConnectionQuality): Boolean {
        val worse = quality > last
        last = quality
        // Another connection, of which nothing was told yet.
        if (quality == ConnectionQuality.UNKNOWN) told = quality
        if (!worse || !quality.isBad) return false
        if (quality <= told && now() - toldAt < AGAIN_AFTER_MS) return false
        told = quality
        toldAt = now()
        return true
    }

    companion object {
        const val AGAIN_AFTER_MS = 10 * 60 * 1000L
    }
}
