package ni.devotion.floaty_chatheads.plugin

import android.app.Application
import android.content.Context
import ni.devotion.floaty_chatheads.services.AutoLaunchLifecycleCallbacks
import ni.devotion.floaty_chatheads.services.ConfigPersistence
import ni.devotion.floaty_chatheads.services.OverlayEngineCache
import ni.devotion.floaty_chatheads.services.OverlayPermissionHandler
import ni.devotion.floaty_chatheads.session.OverlaySession
import ni.devotion.floaty_chatheads.utils.FloatyLog

/**
 * Shows the chathead while the app is in the background and closes it
 * when the app returns, when the shown overlay asked for auto-launch.
 * [context] is the application context of the plugin, if attached.
 */
internal class AutoLaunchController(
    private val context: () -> Context?,
    private val permissions: OverlayPermissionHandler,
) {
    /** Entry point of the last shown overlay, reused by auto-launch. */
    var lastEntryPoint: String? = null

    private var callbacks: AutoLaunchLifecycleCallbacks? = null

    /** Registers the lifecycle callbacks when auto-launch is on, replacing older ones. */
    fun update(appContext: Context) {
        val app = appContext as? Application ?: return
        remove()
        if (!OverlaySession.settings.autoLaunchOnBackground) return
        val created = AutoLaunchLifecycleCallbacks(this, if (StayReady.appInForeground()) 1 else 0)
        app.registerActivityLifecycleCallbacks(created)
        callbacks = created
    }

    fun remove() {
        val registered = callbacks ?: return
        (context() as? Application)?.unregisterActivityLifecycleCallbacks(registered)
        callbacks = null
    }

    /** Shows the chathead when every activity went to the background. */
    fun onAppBackgrounded() {
        if (!OverlaySession.settings.autoLaunchOnBackground) return
        if (OverlaySession.serviceRunning) return reveal()
        val appContext = context() ?: return
        if (!permissions.check(appContext)) return
        val entryPoint = lastEntryPoint ?: ConfigPersistence(appContext).readEntryPoint() ?: return
        try {
            OverlayLauncher.startEngine(appContext, entryPoint)
        } catch (e: Exception) {
            FloatyLog.e { "onAppBackgrounded() engine start failed: $e" }
            return
        }
        if (!OverlayLauncher.startService(appContext, entryPoint)) {
            OverlayEngineCache.releaseIdleEngine(OverlaySession.settings.keepEngineWarmMs)
            return
        }
        val controller = OverlaySession.controller
        if (controller != null) {
            try {
                controller.ensureOverlayEngine(entryPoint)
                controller.persistConfig(entryPoint)
                controller.onMainAppConnected()
                if (controller.chatHeads == null) controller.createWindow()
            } catch (e: Exception) {
                FloatyLog.e { "onAppBackgrounded() failed: $e" }
                controller.abortShow()
                return
            }
        }
        OverlaySession.serviceRunning = true
    }

    /** Creates the window of a service that stayed ready while the app was in the foreground. */
    private fun reveal() {
        val controller = OverlaySession.controller ?: return
        if (controller.chatHeads != null) return
        try {
            controller.createWindow()
        } catch (e: Exception) {
            FloatyLog.e { "reveal() failed: $e" }
            controller.abortShow()
            OverlaySession.serviceRunning = false
        }
    }

    /**
     * Closes the auto-launched chathead when the app returns to the foreground. With
     * [ni.devotion.floaty_chatheads.session.OverlaySettings.stayReadyInForeground] only the window
     * closes and the service keeps running.
     */
    fun onAppForegrounded() {
        if (!OverlaySession.settings.autoLaunchOnBackground) return
        if (!OverlaySession.serviceRunning) return
        if (OverlaySession.settings.stayReadyInForeground) {
            OverlaySession.controller?.closeWindow(false)
            return
        }
        OverlaySession.controller?.closeWindow(true, keepConfig = true)
        OverlaySession.serviceRunning = false
    }
}
