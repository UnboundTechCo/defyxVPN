package de.unboundtech.defyxvpn

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class ConnectionFollowerTest {
    private class FakeHost : ConnectionHost {
        override var isTunnelUp = true
        override var hasApp = false
        override var isAppInFront = false
        var moves = true
        val done = mutableListOf<String>()
        val shown = mutableListOf<Notice>()

        override fun startNextConfig() = moves.also { done += "next" }
        override fun reopenTunnel() { done += "reopen" }
        override fun disconnect() { done += "disconnect" }
        override fun show(notice: Notice) { shown += notice }
        override fun showEnded(notice: Notice) { done += notice.text }
    }

    private val connection = CurrentConnection()
    private val host = FakeHost()
    private val follower = ConnectionFollower(connection, host) { 0L }

    // As CoreMessages passes them on.
    private fun take(vararg messages: String) = messages.forEach {
        connection.take("Data: $it")
        follower.take("Data: $it")
    }

    private val last get() = host.shown.last()
    private val buttons get() = last.buttons.map { it.action }

    @Test
    fun aFineConnectionShowsItsMethod() {
        take("Config label: Germany")
        val notice = follower.connected()
        assertEquals("Connected by Germany", notice.text)
        assertEquals(listOf(NoticeAction.DISCONNECT), notice.buttons.map { it.action })
        assertFalse(notice.popsUp)
    }

    @Test
    fun aBadConnectionIsToldWithTheNextConfig() {
        for ((word, text) in
            listOf("slow" to NoticeText.SLOW, "failing" to NoticeText.FAILING, "dead" to NoticeText.DEAD)) {
            take("Connection quality: $word")
            assertEquals(text.text, last.text)
            assertEquals(listOf(NoticeAction.NEXT_CONFIG, NoticeAction.DISCONNECT), buttons)
            assertEquals("Next config", last.buttons.first().label)
            assertTrue(last.popsUp)
        }
    }

    @Test
    fun theSameQualityAgainShowsNothingNew() {
        take("Connection quality: slow", "Connection quality: slow", "Network status: ok")
        assertEquals(1, host.shown.size)
    }

    @Test
    fun aConnectionThatRecoversSaysSo() {
        take("Config label: Germany", "Connection quality: slow", "Connection quality: ok")
        assertEquals("Connected by Germany", last.text)
        assertFalse(last.popsUp)
    }

    @Test
    fun withASingleConfigItOffersToConnectAgain() {
        take("Config Numbers: 1", "Config item: 1/1", "Connection quality: dead")
        assertEquals(NoticeText.DEAD_ALONE.text, last.text)
        assertEquals("Connect again", last.buttons.first().label)
        assertEquals(NoticeAction.NEXT_CONFIG, buttons.first())
    }

    @Test
    fun nothingPopsUpOverTheOpenApp() {
        host.isAppInFront = true
        take("Connection quality: dead")
        assertEquals(NoticeText.DEAD.text, last.text)
        assertFalse(last.popsUp)
    }

    @Test
    fun withoutATunnelNothingIsShown() {
        host.isTunnelUp = false
        take("VPN connecting", "VPN connected", "Connection quality: dead", "VPN failed")
        follower.nextConfig()
        assertTrue(host.shown.isEmpty())
        assertTrue(host.done.isEmpty())
    }

    @Test
    fun theFirstConnectHasNothingToDisconnectYet() {
        host.isTunnelUp = false
        assertTrue(follower.connecting().buttons.isEmpty())
        host.isTunnelUp = true
        assertEquals(1, follower.connecting().buttons.size)
    }

    // The app doesn't open the tunnel after a move it didn't start.
    @Test
    fun aMoveAskedForHereEndsHereWithOrWithoutTheApp() {
        for (hasApp in listOf(false, true)) {
            host.hasApp = hasApp
            host.done.clear()
            follower.nextConfig()
            assertEquals(NoticeText.CONNECTING.text, last.text)
            take("VPN connecting", "VPN connected")
            assertEquals(listOf("next", "reopen"), host.done)
        }
    }

    @Test
    fun aMoveOfTheAppEndsInTheApp() {
        host.hasApp = true
        take("Config label: Germany", "VPN connecting")
        assertEquals(NoticeText.CONNECTING.text, last.text)
        take("VPN connected")
        assertEquals("Connected by Germany", last.text)
        assertTrue(host.done.isEmpty())
    }

    @Test
    fun aMoveOfAnAppClosedMeanwhileEndsHere() {
        host.hasApp = true
        take("VPN connecting")
        host.hasApp = false
        take("VPN connected")
        assertEquals(listOf("reopen"), host.done)
    }

    @Test
    fun aSecondTapWhileMovingDoesNothing() {
        follower.nextConfig()
        follower.nextConfig()
        assertEquals(listOf("next"), host.done)
        take("VPN connecting", "VPN connected")
        follower.nextConfig()
        assertEquals(listOf("next", "reopen", "next"), host.done)
    }

    @Test
    fun aRefusedMoveLeavesWhatIsShown() {
        take("Connection quality: dead")
        host.moves = false
        follower.nextConfig()
        assertEquals(NoticeText.DEAD.text, last.text)
        take("VPN connecting", "VPN connected")
        assertEquals("a later move of the app", listOf("next", "reopen"), host.done)
    }

    @Test
    fun whenNothingConnectsTheVpnEndsAndSaysSo() {
        follower.nextConfig()
        take("VPN connecting", "VPN failed")
        assertEquals(listOf("next", NoticeText.NOTHING_CONNECTED.text, "disconnect"), host.done)
    }

    @Test
    fun anAppThatRunsEndsItItself() {
        host.hasApp = true
        take("VPN connecting", "VPN failed")
        assertEquals(listOf(NoticeText.NOTHING_CONNECTED.text), host.done)
        host.done.clear()
        host.isAppInFront = true
        take("VPN connecting", "VPN failed")
        assertTrue(host.done.isEmpty())
    }

    @Test
    fun anotherConnectionIsToldOfAfresh() {
        take("Connection quality: slow", "VPN connecting", "VPN connected")
        follower.connected()
        take("Connection quality: slow")
        assertTrue(last.popsUp)
    }

    @Test
    fun aLateWordOnTheConfigItLeavesIsNotShown() {
        take("VPN connecting", "Connection quality: dead")
        assertEquals(NoticeText.CONNECTING.text, last.text)
    }
}
