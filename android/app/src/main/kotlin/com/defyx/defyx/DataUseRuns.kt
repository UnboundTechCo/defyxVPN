package de.unboundtech.defyxvpn

/**
 * The core's counts of the data that went through, each run of the core one
 * JSON object: [ended] holds those of earlier processes, which the app
 * hasn't seen to their end. Each is told once.
 */
internal class DataUseRuns(private var ended: List<String>) {
    /** What the app gets: the ended runs, then the [running] one. */
    @Synchronized
    fun tell(running: String): String {
        val runs = ended + running
        ended = emptyList()
        return runs.joinToString(",", "[", "]")
    }

    /**
     * What to keep on the device at the time [now] (Unix milliseconds), for
     * the case that the process ends: the [running] one with it as "until".
     */
    @Synchronized
    fun keep(running: String, now: Long): List<String> =
            (ended + (running.removeSuffix("}") + ",\"until\":$now}")).takeLast(MOST)

    private companion object {
        /** So many processes can end before the app is opened again. */
        const val MOST = 20
    }
}
