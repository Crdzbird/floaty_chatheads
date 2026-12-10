package ni.devotion.floaty_chatheads.services

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.os.Build
import androidx.core.app.NotificationCompat
import ni.devotion.floaty_chatheads.R
import ni.devotion.floaty_chatheads.session.OverlayIcons
import ni.devotion.floaty_chatheads.session.OverlaySettings
import ni.devotion.floaty_chatheads.utils.Constants
import ni.devotion.floaty_chatheads.utils.NotificationVisibility

/** Builds the foreground-service notification of the overlay and its channel. */
internal class NotificationFactory(private val context: Context) {
    /** Creates the low-importance channel on Android 8 and later. */
    fun createChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val channel = NotificationChannel(
            Constants.NOTIFICATION_CHANNEL_ID,
            context.getString(R.string.floaty_notification_channel_name),
            NotificationManager.IMPORTANCE_LOW,
        )
        context.getSystemService(NotificationManager::class.java).createNotificationChannel(channel)
    }

    /** The notification for [settings], opening the app when tapped. */
    fun build(settings: OverlaySettings, icons: OverlayIcons): Notification {
        val builder = NotificationCompat.Builder(context, Constants.NOTIFICATION_CHANNEL_ID)
            .setContentTitle(title(settings))
            .setContentIntent(launchIntent())
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .setVisibility(visibility(settings.notificationVisibility))
            .setSmallIcon(R.drawable.ic_chathead)
        settings.notificationDescription?.let { builder.setContentText(it) }
        icons.notification?.let { builder.setLargeIcon(it) }
        return builder.build()
    }

    /** Removes the notification from the shade. */
    fun cancel() {
        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        manager.cancel(Constants.NOTIFICATION_ID)
    }

    private fun title(settings: OverlaySettings): String {
        if (settings.notificationDescription != null) return settings.notificationTitle
        return context.getString(R.string.floaty_notification_running, settings.notificationTitle)
    }

    private fun launchIntent(): PendingIntent {
        val flags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        } else {
            PendingIntent.FLAG_UPDATE_CURRENT
        }
        val intent = context.packageManager.getLaunchIntentForPackage(context.packageName)
        return PendingIntent.getActivity(context, 0, intent, flags)
    }

    private fun visibility(visibility: NotificationVisibility): Int = when (visibility) {
        NotificationVisibility.PUBLIC -> NotificationCompat.VISIBILITY_PUBLIC
        NotificationVisibility.SECRET -> NotificationCompat.VISIBILITY_SECRET
        NotificationVisibility.PRIVATE -> NotificationCompat.VISIBILITY_PRIVATE
    }
}
