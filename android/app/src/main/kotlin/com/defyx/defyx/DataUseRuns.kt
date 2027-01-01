package de.unboundtech.defyxvpn

import java.util.Calendar

/**
 * The core's counts of the data that went through, each run of the core one
 * JSON object: [ended] holds those of earlier processes, which the app
 * hasn't seen to their end, and the sums of this one at the end of each
 * earlier day, so the app can tell the days apart. Each is told once.
 */
internal class DataUseRuns(private var ended: List<String>) {
    /** The running one as it was kept last, and when. */
    private var last: Pair<String, Long>? = null

    /** What the app gets at the time [now]: the [ended] runs, then the [running] one. */
    @Synchronized
    fun tell(running: String, now: Long): String {
        endDayBefore(now)
        val runs = ended + running
        ended = emptyList()
        return runs.joinToString(",", "[", "]")
    }

    /**
     * What to keep on the device at the time [now] (Unix milliseconds), for
     * the case that the process ends: the [running] one with it as "until".
     */
    @Synchronized
    fun keep(running: String, now: Long): List<String> {
        endDayBefore(now)
        val line = running.removeSuffix("}") + ",\"until\":$now}"
        last = line to now
        return (ended + line).takeLast(MOST)
    }

    /** Puts what was kept last with the [ended] ones, if that was on another day than [now]. */
    private fun endDayBefore(now: Long) {
        val (line, kept) = last ?: return
        if (dayOf(kept) == dayOf(now)) return
        ended = (ended + line).takeLast(MOST)
        last = null
    }

    private fun dayOf(time: Long): Pair<Int, Int> =
            Calendar.getInstance().run {
                timeInMillis = time
                get(Calendar.YEAR) to get(Calendar.DAY_OF_YEAR)
            }

    private companion object {
        /** So many processes and days can end before the app is opened again. */
        const val MOST = 20
    }
}
