package de.unboundtech.defyxvpn

/**
 * Tells a move to another network from news about the one the device is on.
 * [offline] says whether the device had no network when the watch started.
 */
internal class NetworkMoves<N : Any>(private var offline: Boolean) {
    private var current: N? = null

    /**
     * Whether being on [network] now is a move. The first network of all is
     * the one the device was on already, unless it had none.
     */
    fun on(network: N): Boolean {
        if (network == current) return false
        val moved = offline || current != null
        current = network
        offline = false
        return moved
    }

    /** Whether losing [network] leaves the device without one. */
    fun lost(network: N): Boolean {
        if (network != current) return false
        current = null
        offline = true
        return true
    }
}
