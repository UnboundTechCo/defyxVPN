package de.unboundtech.defyxvpn

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import androidx.core.app.NotificationCompat

/**
 * The VPN service's notification. It is one notification on two channels:
 * the quiet one, and one that makes it pop up on the screen, without a sound,
 * when the user should look at the connection. Android takes the channel of
 * each update, and the user can turn the second off by itself.
 */
internal class VpnNotification(private val context: Context) {
    companion object {
        /** The service's own, there for as long as the VPN. */
        const val ID = 1

        // Says why the VPN ended; the user dismisses it.
        private const val ENDED_ID = 2
        private const val TITLE = "DefyxVPN"
        private const val QUIET = "defyx_vpn_channel"
        private const val ALERTS = "defyx_vpn_alerts"

        // Not 0, which is the Quick Settings tile's: the two open the same
        // activity, and a tap here would then do what the tile last asked for.
        private const val REQUEST = 1
        private const val FLAGS = PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
    }

    private val manager =
        context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

    fun createChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val channel = NotificationChannel(QUIET, "DefyxVPN Service", NotificationManager.IMPORTANCE_LOW)
        channel.description = "Keep DefyxVPN running in background"
        channel.setShowBadge(false)
        manager.createNotificationChannel(channel)
    }

    fun show(notice: Notice) = manager.notify(ID, build(notice))

    fun showEnded(notice: Notice) =
        manager.notify(ENDED_ID, builder(notice).setAutoCancel(true).build())

    fun clear() = manager.cancel(ID)

    /** [notice] as the running service's notification, which stays until it stops. */
    fun build(notice: Notice): Notification {
        manager.cancel(ENDED_ID)
        return builder(notice)
            .setOngoing(true)
            .setAutoCancel(false)
            .setCategory(NotificationCompat.CATEGORY_SERVICE)
            .setForegroundServiceBehavior(NotificationCompat.FOREGROUND_SERVICE_IMMEDIATE)
            .build()
    }

    private fun builder(notice: Notice): NotificationCompat.Builder {
        val popsUp = notice.popsUp && alertsAllowed()
        val builder = NotificationCompat.Builder(context, if (popsUp) ALERTS else QUIET)
            .setContentTitle(TITLE)
            .setContentText(notice.text)
            .setStyle(NotificationCompat.BigTextStyle().bigText(notice.text))
            .setSmallIcon(R.drawable.ic_stat_vpn)
            .setContentIntent(openApp())
            .setPriority(if (popsUp) NotificationCompat.PRIORITY_HIGH else NotificationCompat.PRIORITY_LOW)
        notice.buttons.forEach { builder.addAction(icon(it.action), it.label, ask(it.action)) }
        return builder
    }

    /**
     * Whether the user left the alerts channel on, which is made here, with
     * its name in the app's language. Android turns a channel that is off on
     * again when a running service uses it, so it isn't used then.
     */
    private fun alertsAllowed(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return true
        val channel =
            NotificationChannel(ALERTS, NoticeText.ALERTS.text, NotificationManager.IMPORTANCE_HIGH)
        channel.setSound(null, null)
        channel.enableVibration(false)
        channel.setShowBadge(false)
        manager.createNotificationChannel(channel)
        return manager.getNotificationChannel(ALERTS)?.importance != NotificationManager.IMPORTANCE_NONE
    }

    private fun openApp(): PendingIntent {
        val intent = Intent(context, MainActivity::class.java)
            .setFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
        return PendingIntent.getActivity(context, REQUEST, intent, FLAGS)
    }

    private fun ask(action: NoticeAction): PendingIntent {
        val intent = Intent(context, DefyxVpnService::class.java).setAction(action.intent)
        return PendingIntent.getService(context, REQUEST, intent, FLAGS)
    }

    private fun icon(action: NoticeAction) = when (action) {
        NoticeAction.NEXT_CONFIG -> android.R.drawable.ic_media_next
        NoticeAction.DISCONNECT -> android.R.drawable.ic_menu_close_clear_cancel
    }
}
