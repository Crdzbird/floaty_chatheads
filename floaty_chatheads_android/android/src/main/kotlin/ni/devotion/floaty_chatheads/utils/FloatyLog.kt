package ni.devotion.floaty_chatheads.utils

import android.util.Log
import ni.devotion.floaty_chatheads.session.OverlaySession

/**
 * Debug logging that only runs when the overlay's debug mode is on. The
 * message is built lazily, so nothing is allocated when debug is off.
 */
internal object FloatyLog {
    /** Log tag of every plugin message. */
    const val TAG = "FloatyDebug"

    inline fun d(message: () -> String) {
        if (OverlaySession.settings.debugMode) Log.d(TAG, message())
    }

    inline fun w(message: () -> String) {
        if (OverlaySession.settings.debugMode) Log.w(TAG, message())
    }

    inline fun e(message: () -> String) {
        if (OverlaySession.settings.debugMode) Log.e(TAG, message())
    }
}
