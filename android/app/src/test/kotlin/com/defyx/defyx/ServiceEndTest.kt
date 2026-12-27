package de.unboundtech.defyxvpn

import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

// Run with: cd android && ./gradlew :app:testDebugUnitTest
class ServiceEndTest {
    private val end = ServiceEnd()

    // Another VPN took over, say: the app hears of it only so.
    @Test
    fun anEndNobodyAskedForReachesTheApp() {
        end.opening()
        assertTrue(ProgressStreamHandler.isState(end.message))
    }

    // It comes when the user may be connecting again already.
    @Test
    fun anEndTheAppAskedForIsNotNewsToIt() {
        end.opening()
        end.appAsked()
        assertFalse(ProgressStreamHandler.isState(end.message))
    }

    // A quick connect can get the service that is about to be destroyed.
    @Test
    fun theEndOfTheNextTunnelIsNewsAgain() {
        end.appAsked()
        end.opening()
        assertTrue(ProgressStreamHandler.isState(end.message))
    }
}
