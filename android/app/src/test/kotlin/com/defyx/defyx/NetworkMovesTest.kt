package de.unboundtech.defyxvpn

import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

// Run with: cd android && ./gradlew :app:testDebugUnitTest
class NetworkMovesTest {
    @Test
    fun theNetworkTheDeviceWasOnIsNoMove() {
        val moves = NetworkMoves<String>(offline = false)
        assertFalse(moves.on("wifi"))
        assertTrue(moves.on("mobile"))
        assertTrue(moves.on("wifi"))
    }

    // Android tells of the same network again when its signal or speed changes.
    @Test
    fun newsAboutTheSameNetworkIsNoMove() {
        val moves = NetworkMoves<String>(offline = false)
        moves.on("wifi")
        assertFalse(moves.on("wifi"))
        moves.on("mobile")
        assertFalse(moves.on("mobile"))
    }

    @Test
    fun theFirstNetworkOfADeviceWithoutOneIsAMove() {
        assertTrue(NetworkMoves<String>(offline = true).on("wifi"))
    }

    @Test
    fun losingTheNetworkAndFindingItAgainAreTwoMoves() {
        val moves = NetworkMoves<String>(offline = false)
        moves.on("wifi")
        assertTrue(moves.lost("wifi"))
        assertTrue(moves.on("wifi"))
    }

    // The old network goes some time after the device moved to a new one.
    @Test
    fun losingAnotherNetworkIsNoMove() {
        val moves = NetworkMoves<String>(offline = false)
        moves.on("wifi")
        moves.on("mobile")
        assertFalse(moves.lost("wifi"))
        assertFalse(moves.on("mobile"))
    }
}
