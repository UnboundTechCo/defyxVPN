package de.unboundtech.defyxvpn

import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.service.quicksettings.Tile
import android.service.quicksettings.TileService
import android.util.Log

/**
 * The Quick Settings tile. Connecting opens the app and connects there, as a
 * tap on the connect button would. Disconnecting opens the app too, for the
 * ad shown there, except for premium users (no ads): their tile disconnects
 * without opening it.
 */
class VpnTileService : TileService() {
    companion object {
        private const val TAG = "VpnTileService"

        /** What the app is asked to do; MainActivity hands it to Flutter. */
        const val EXTRA_ACTION = "de.unboundtech.defyxvpn.TILE_ACTION"
        const val ACTION_CONNECT = "connect"
        const val ACTION_DISCONNECT = "disconnect"

        private const val PREFS = "defyx_tile"
        private const val KEY_PREMIUM = "premium"

        /** Flutter sets it whenever the premium status is known. */
        fun setPremium(context: Context, premium: Boolean) {
            context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
                    .edit()
                    .putBoolean(KEY_PREMIUM, premium)
                    .apply()
        }

        private fun isPremium(context: Context) =
                context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
                        .getBoolean(KEY_PREMIUM, false)
    }

    private val mainHandler = Handler(Looper.getMainLooper())

    // The service reports from its own threads.
    private val statusObserver: (String) -> Unit = { status ->
        mainHandler.post { show(status == "connected") }
    }

    // Up to Android 12 this throws, ending the app, when System UI died while
    // it was binding the tile. No binder is the answer Android 13 gives then;
    // System UI binds again once it is back.
    override fun onBind(intent: Intent): IBinder? =
            try {
                super.onBind(intent)
            } catch (e: RuntimeException) {
                Log.w(TAG, "System UI is gone, not binding the tile", e)
                null
            }

    override fun onStartListening() {
        super.onStartListening()
        DefyxVpnService.addStatusObserver(statusObserver)
        show(DefyxVpnService.isConnected())
    }

    override fun onStopListening() {
        DefyxVpnService.removeStatusObserver(statusObserver)
        super.onStopListening()
    }

    override fun onClick() {
        super.onClick()
        // Nothing changes from the lock screen without unlocking first.
        if (isLocked) unlockAndRun { act() } else act()
    }

    private fun act() {
        val connected = DefyxVpnService.isConnected()
        if (connected && isPremium(this) && disconnect()) return
        openApp(if (connected) ACTION_DISCONNECT else ACTION_CONNECT)
    }

    // The notification's Disconnect, sent to the running foreground service.
    private fun disconnect(): Boolean =
            try {
                startService(
                        Intent(this, DefyxVpnService::class.java)
                                .setAction(NoticeAction.DISCONNECT.intent)
                )
                true
            } catch (e: IllegalStateException) {
                Log.w(TAG, "Disconnect from the tile refused, opening the app", e)
                false
            }

    private fun openApp(action: String) {
        val intent =
                Intent(this, MainActivity::class.java).apply {
                    putExtra(EXTRA_ACTION, action)
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startActivityAndCollapse(
                    PendingIntent.getActivity(
                            this,
                            0,
                            intent,
                            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
                    )
            )
        } else {
            // Apps targeting Android 14 must pass a PendingIntent there.
            @Suppress("DEPRECATION") startActivityAndCollapse(intent)
        }
    }

    private fun show(connected: Boolean) {
        val tile = qsTile ?: return
        tile.state = if (connected) Tile.STATE_ACTIVE else Tile.STATE_INACTIVE
        tile.updateTile()
    }
}
