package de.unboundtech.defyxvpn

import java.io.Closeable
import java.io.IOException
import java.util.concurrent.CyclicBarrier
import java.util.concurrent.atomic.AtomicInteger
import kotlin.concurrent.thread
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertSame
import org.junit.Assert.assertTrue
import org.junit.Test

// Run with: cd android && ./gradlew :app:testDebugUnitTest
class TunnelHandleTest {
    private class FakeInterface : Closeable {
        val closed = AtomicInteger()

        override fun close() {
            closed.incrementAndGet()
        }
    }

    // A disconnect and Android destroying the service, at the same moment.
    @Test
    fun twoThreadsReleasingAtOnceCloseItOnce() {
        repeat(2_000) {
            val opened = FakeInterface()
            val tunnel = TunnelHandle<FakeInterface>().apply { replace(opened) }
            val together = CyclicBarrier(2)
            List(2) {
                thread {
                    together.await()
                    tunnel.close()
                }
            }.forEach { it.join() }
            assertEquals(1, opened.closed.get())
            assertFalse(tunnel.isOpen)
        }
    }

    // A reconnect keeps the old interface until the new tunnel runs.
    @Test
    fun aNewInterfaceHandsBackTheOneBeforeStillOpen() {
        val first = FakeInterface()
        val second = FakeInterface()
        val tunnel = TunnelHandle<FakeInterface>()

        assertNull(tunnel.replace(first))
        assertSame(first, tunnel.replace(second))
        assertEquals(0, first.closed.get())
        assertTrue(tunnel.isOpen)

        tunnel.close()
        assertEquals(0, first.closed.get())
        assertEquals(1, second.closed.get())
    }

    @Test
    fun closingAgainOrWithNothingOpenDoesNothing() {
        val opened = FakeInterface()
        val tunnel = TunnelHandle<FakeInterface>()
        tunnel.close()
        tunnel.replace(opened)
        tunnel.close()
        tunnel.close()
        assertEquals(1, opened.closed.get())
    }

    @Test
    fun anInterfaceThatFailsToCloseIsGoneAllTheSame() {
        val tunnel = TunnelHandle<Closeable>()
        tunnel.replace(Closeable { throw IOException("already closed") })
        tunnel.close()
        assertFalse(tunnel.isOpen)
    }
}
