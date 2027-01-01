package de.unboundtech.defyxvpn

import java.util.Calendar
import org.junit.Assert.assertEquals
import org.junit.Test

// Run with: cd android && ./gradlew :app:testDebugUnitTest
class DataUseRunsTest {
    private val runs = DataUseRuns(listOf("{\"since\":1,\"until\":5}"))

    // The user closed the app, disconnected from the notification, and Android
    // ended the process: what went through until then isn't lost.
    @Test
    fun theAppHearsOfARunThatEndedWithoutItOnce() {
        assertEquals("[{\"since\":1,\"until\":5},{\"since\":7}]", runs.tell("{\"since\":7}", now = 8))
        assertEquals("[{\"since\":7,\"up\":2}]", runs.tell("{\"since\":7,\"up\":2}", now = 8))
    }

    @Test
    fun theRunningOneIsKeptWithTheTime() {
        assertEquals(
                listOf("{\"since\":1,\"until\":5}", "{\"since\":7,\"until\":9}"),
                runs.keep("{\"since\":7}", now = 9),
        )
        runs.tell("{\"since\":7}", now = 8)
        assertEquals(listOf("{\"since\":7,\"until\":12}"), runs.keep("{\"since\":7}", now = 12))
    }

    @Test
    fun itKeepsNoMoreThanTwentyRuns() {
        val many = DataUseRuns(List(20) { "{\"since\":$it}" })
        val kept = many.keep("{\"since\":20}", now = 30)
        assertEquals(20, kept.size)
        assertEquals("{\"since\":1}", kept.first())
        assertEquals("{\"since\":20,\"until\":30}", kept.last())
    }

    // The app isn't opened for two days while the VPN stays on: each day keeps
    // what went through on it.
    @Test
    fun aRunOverMidnightIsToldWithWhatEachDayEndedWith() {
        val day = 86_400_000L
        val noon =
                Calendar.getInstance().run {
                    set(Calendar.HOUR_OF_DAY, 12)
                    timeInMillis
                }
        val one = DataUseRuns(emptyList())
        one.keep("{\"up\":10}", now = noon - 1)
        one.keep("{\"up\":20}", now = noon)
        one.keep("{\"up\":50}", now = noon + day)
        // Should the process end now, no day is lost.
        assertEquals(
                listOf("{\"up\":20,\"until\":$noon}", "{\"up\":50,\"until\":${noon + day}}"),
                one.keep("{\"up\":50}", now = noon + day),
        )
        assertEquals(
                "[{\"up\":20,\"until\":$noon},{\"up\":50,\"until\":${noon + day}},{\"up\":60}]",
                one.tell("{\"up\":60}", now = noon + 2 * day),
        )
        assertEquals("[{\"up\":61}]", one.tell("{\"up\":61}", now = noon + 2 * day))
    }
}
