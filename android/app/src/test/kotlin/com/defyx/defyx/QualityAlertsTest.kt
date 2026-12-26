package de.unboundtech.defyxvpn

import de.unboundtech.defyxvpn.ConnectionQuality.DEAD
import de.unboundtech.defyxvpn.ConnectionQuality.FAILING
import de.unboundtech.defyxvpn.ConnectionQuality.OK
import de.unboundtech.defyxvpn.ConnectionQuality.SLOW
import de.unboundtech.defyxvpn.ConnectionQuality.UNKNOWN
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class QualityAlertsTest {
    private var time = 0L
    private val alerts = QualityAlerts { time }

    @Test
    fun aFineConnectionPopsNothingUp() {
        assertFalse(alerts.take(UNKNOWN))
        assertFalse(alerts.take(OK))
    }

    @Test
    fun itPopsUpEachTimeItGetsWorse() {
        assertTrue(alerts.take(SLOW))
        assertTrue(alerts.take(FAILING))
        assertTrue(alerts.take(DEAD))
    }

    @Test
    fun theSameAgainPopsNothingUp() {
        assertTrue(alerts.take(DEAD))
        time += QualityAlerts.AGAIN_AFTER_MS
        assertFalse(alerts.take(DEAD))
    }

    @Test
    fun gettingBetterPopsNothingUp() {
        assertTrue(alerts.take(DEAD))
        assertFalse(alerts.take(SLOW))
        assertFalse(alerts.take(OK))
    }

    @Test
    fun anUnsteadyConnectionPopsUpAgainOnlyAfterAWhile() {
        assertTrue(alerts.take(SLOW))
        time += QualityAlerts.AGAIN_AFTER_MS - 1
        assertFalse(alerts.take(OK))
        assertFalse(alerts.take(SLOW))
        time += 1
        assertFalse(alerts.take(OK))
        assertTrue(alerts.take(SLOW))
    }

    // Slow after dead is no news, but dead after slow is.
    @Test
    fun recoveringInPartCountsToo() {
        assertTrue(alerts.take(DEAD))
        assertFalse(alerts.take(SLOW))
        time += QualityAlerts.AGAIN_AFTER_MS
        assertTrue(alerts.take(DEAD))
    }

    @Test
    fun anotherConnectionStartsAfresh() {
        assertTrue(alerts.take(DEAD))
        assertFalse(alerts.take(UNKNOWN))
        assertTrue(alerts.take(SLOW))
    }
}
