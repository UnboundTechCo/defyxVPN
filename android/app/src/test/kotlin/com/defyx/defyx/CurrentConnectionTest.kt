package de.unboundtech.defyxvpn

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class CurrentConnectionTest {
    private val connection = CurrentConnection()

    private fun take(vararg messages: String) = messages.forEach { connection.take("Data: $it") }

    @Test
    fun everyQualityTheCoreNamesIsRead() {
        for ((word, quality) in
            listOf(
                "ok" to ConnectionQuality.OK,
                "slow" to ConnectionQuality.SLOW,
                "failing" to ConnectionQuality.FAILING,
                "dead" to ConnectionQuality.DEAD,
                "of a later core" to ConnectionQuality.UNKNOWN,
            )) {
            take("Connection quality: $word")
            assertEquals(quality, connection.quality)
        }
        assertNull(ConnectionQuality.of("Data: VPN connected"))
    }

    @Test
    fun theMessageOfAQualityNamesIt() {
        for (quality in ConnectionQuality.entries) {
            assertEquals(quality, ConnectionQuality.of(quality.message))
        }
    }

    @Test
    fun anotherConnectionOrConfigIsNotJudgedYet() {
        for (next in listOf("VPN connecting", "VPN connected", "VPN stopped", "Config item: 2/5")) {
            take("Connection quality: dead", next)
            assertEquals(next, ConnectionQuality.UNKNOWN, connection.quality)
        }
    }

    @Test
    fun otherMessagesLeaveTheQuality() {
        take("Connection quality: slow", "Config index: 2", "Network status: ok", "Config history: 1")
        assertEquals(ConnectionQuality.SLOW, connection.quality)
    }

    @Test
    fun theMethodIsTheLastLabel() {
        take("Config label: Fastlane", "Config label: Germany")
        assertEquals("Germany", connection.method)
    }

    @Test
    fun oneStepWithOneConfigLeavesNowhereToMoveTo() {
        assertTrue("not known yet", connection.canMove)
        take("Config Numbers: 1", "Config item: 1/1")
        assertFalse(connection.canMove)
        take("Config item: 1/3")
        assertTrue("other configs", connection.canMove)
        take("Config item: 1/1", "Config Numbers: 4")
        assertTrue("other steps", connection.canMove)
        take("Config Numbers: ?", "Config item: ?")
        assertTrue("unreadable", connection.canMove)
    }
}
