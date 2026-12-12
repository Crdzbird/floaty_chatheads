package ni.devotion.floaty_chatheads.plugin

import android.app.ActivityManager
import ni.devotion.floaty_chatheads.session.OverlaySettings

/**
 * Decides whether the overlay service runs without a window because the app
 * is in the foreground and [OverlaySettings.stayReadyInForeground] is on. The
 * service then keeps the process alive, so the chathead also shows when the
 * app is closed straight from the foreground, such as swiped away from Recents.
 */
internal object StayReady {
    /** True when [settings] hold the window back while [foreground] is true. */
    fun holds(settings: OverlaySettings, foreground: Boolean): Boolean =
        settings.autoLaunchOnBackground && settings.stayReadyInForeground && foreground

    /** True when [settings] hold the window back now. */
    fun holdsNow(settings: OverlaySettings): Boolean = holds(settings, appInForeground())

    /** True while one of the app's activities is in the foreground. */
    fun appInForeground(): Boolean {
        val state = ActivityManager.RunningAppProcessInfo()
        ActivityManager.getMyMemoryState(state)
        return state.importance <= ActivityManager.RunningAppProcessInfo.IMPORTANCE_FOREGROUND
    }
}
