package de.unboundtech.defyxvpn

import org.junit.Assert.assertEquals
import org.junit.Test

// Run with: cd android && ./gradlew :app:testDebugUnitTest
class DataUseRunsTest {
    private val runs = DataUseRuns(listOf("{\"since\":1,\"until\":5}"))

    // The user closed the app, disconnected from the notification, and Android
    // ended the process: what went through until then isn't lost.
    @Test
    fun theAppHearsOfARunThatEndedWithoutItOnce() {
        assertEquals("[{\"since\":1,\"until\":5},{\"since\":7}]", runs.tell("{\"since\":7}"))
        assertEquals("[{\"since\":7,\"up\":2}]", runs.tell("{\"since\":7,\"up\":2}"))
    }

    @Test
    fun theRunningOneIsKeptWithTheTime() {
        assertEquals(
                listOf("{\"since\":1,\"until\":5}", "{\"since\":7,\"until\":9}"),
                runs.keep("{\"since\":7}", now = 9),
        )
        runs.tell("{\"since\":7}")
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
}
