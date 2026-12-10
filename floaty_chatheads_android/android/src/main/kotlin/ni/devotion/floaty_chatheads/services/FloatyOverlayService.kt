package ni.devotion.floaty_chatheads.services

import android.app.Service
import android.content.Intent
import android.content.pm.ServiceInfo
import android.content.res.Configuration
import android.os.Build
import android.os.IBinder
import android.provider.Settings
import ni.devotion.floaty_chatheads.session.OverlaySession
import ni.devotion.floaty_chatheads.utils.Constants
import ni.devotion.floaty_chatheads.utils.FloatyLog

/**
 * Foreground service that keeps the overlay process alive. It owns the
 * notification and the foreground lifecycle; the overlay itself is run
 * by its [OverlayController], published as [OverlaySession.controller].
 */
class FloatyOverlayService : Service() {
    private val notifications = NotificationFactory(this)
    private var controller: OverlayController? = null

    override fun onCreate() {
        FloatyLog.d { "onCreate() called. controller=${OverlaySession.controller}" }
        val created = OverlayController(this, ::stop)
        controller = created
        OverlaySession.controller = created
        notifications.createChannel()
        startInForeground()
        created.start()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        startInForeground()
        if (!Settings.canDrawOverlays(this)) {
            FloatyLog.w { "onStartCommand() overlay permission missing, stopping" }
            stopSelf()
            return START_NOT_STICKY
        }
        if (controller?.onStartCommand(intent) != true) {
            stopSelf()
            return START_NOT_STICKY
        }
        if (OverlaySession.settings.persistOnAppClose) return START_STICKY
        return START_NOT_STICKY
    }

    override fun onConfigurationChanged(newConfig: Configuration) {
        super.onConfigurationChanged(newConfig)
        controller?.onConfigurationChanged()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onDestroy() {
        FloatyLog.d { "onDestroy() called. controller=${OverlaySession.controller}" }
        controller?.onServiceDestroyed()
        notifications.cancel()
        super.onDestroy()
    }

    private fun startInForeground() {
        val notification = notifications.build(OverlaySession.settings, OverlaySession.icons)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startForeground(
                Constants.NOTIFICATION_ID,
                notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE,
            )
            return
        }
        startForeground(Constants.NOTIFICATION_ID, notification)
    }

    private fun stop() {
        stopForeground(STOP_FOREGROUND_REMOVE)
        notifications.cancel()
        stopSelf()
    }
}
