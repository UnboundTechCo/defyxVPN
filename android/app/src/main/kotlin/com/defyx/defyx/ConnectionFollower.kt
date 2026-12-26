package de.unboundtech.defyxvpn

/** What [ConnectionFollower] sees and does; DefyxVpnService, and a fake in its tests. */
internal interface ConnectionHost {
    val isTunnelUp: Boolean

    /** Flutter runs, and ends its own moves itself. */
    val hasApp: Boolean

    /** The user is looking at the app, which tells them the same. */
    val isAppInFront: Boolean

    /** Asks the core for the next config; false when it refused. */
    fun startNextConfig(): Boolean

    /**
     * Opens the tunnel again as it was, as after every move, and calls
     * [ConnectionFollower.ended] when that fails.
     */
    fun reopenTunnel()

    /** Closes the tunnel and stops the core. */
    fun disconnect()

    fun show(notice: Notice)

    /** Shows [notice] by itself: it stays when the VPN is gone. */
    fun showEnded(notice: Notice)
}

/**
 * What the VPN service makes of the core's messages while the tunnel is up.
 * Its notification follows [connection]: it says when the connection is
 * slow, fails the apps or is dead, and offers the next config. The service
 * runs on when the app is closed, so it also ends the moves that the app
 * can't: those asked for in the notification, and any while it is closed.
 */
internal class ConnectionFollower(
    private val connection: CurrentConnection,
    private val host: ConnectionHost,
    now: () -> Long,
) : CoreMessageListener {
    private val alerts = QualityAlerts(now)
    private var shown = ConnectionQuality.UNKNOWN
    private var moving = false
    private var askedHere = false

    /** What to show while the tunnel opens, or a move is under way. */
    @Synchronized
    fun connecting(): Notice {
        shown = ConnectionQuality.UNKNOWN
        alerts.take(shown)
        return Notice(NoticeText.CONNECTING.text, if (host.isTunnelUp) listOf(disconnect) else emptyList())
    }

    /** What to show of the connection in use. */
    @Synchronized
    fun connected(): Notice {
        shown = connection.quality
        val popsUp = alerts.take(shown) && !host.isAppInFront
        if (!shown.isBad) {
            return Notice(NoticeText.CONNECTED.text.replace("{method}", connection.method), listOf(disconnect))
        }
        val canMove = connection.canMove
        val next = if (canMove) NoticeText.NEXT_CONFIG else NoticeText.CONNECT_AGAIN
        val buttons = listOf(NoticeButton(next.text, NoticeAction.NEXT_CONFIG), disconnect)
        return Notice(NoticeText.of(shown, canMove).text, buttons, popsUp)
    }

    /** The next config, asked for in the notification. */
    @Synchronized
    fun nextConfig() {
        if (moving || !host.isTunnelUp) return
        askedHere = host.startNextConfig()
        moving = askedHere
        if (moving) host.show(connecting())
    }

    /** Takes one of the core's messages, once [connection] has. */
    @Synchronized
    override fun take(message: String) {
        if (!host.isTunnelUp) {
            moveEnded()
            return
        }
        when {
            message.startsWith("Data: VPN connecting") -> {
                moving = true
                host.show(connecting())
            }
            message.startsWith("Data: VPN connected") -> {
                val endsHere = askedHere || !host.hasApp
                moveEnded()
                if (endsHere) host.reopenTunnel() else host.show(connected())
            }
            message.startsWith("Data: VPN failed") -> {
                moveEnded()
                if (host.hasApp) tellEnded() else ended()
            }
            message.startsWith("Data: VPN cancelled") -> moveEnded()
            !moving && connection.quality != shown -> host.show(connected())
        }
    }

    /** Nothing is connected any more, and the app doesn't take care of it. */
    @Synchronized
    fun ended() {
        tellEnded()
        host.disconnect()
    }

    private fun tellEnded() {
        if (!host.isAppInFront) host.showEnded(Notice(NoticeText.NOTHING_CONNECTED.text, popsUp = true))
    }

    private fun moveEnded() {
        moving = false
        askedHere = false
    }

    private val disconnect
        get() = NoticeButton(NoticeText.DISCONNECT.text, NoticeAction.DISCONNECT)
}
