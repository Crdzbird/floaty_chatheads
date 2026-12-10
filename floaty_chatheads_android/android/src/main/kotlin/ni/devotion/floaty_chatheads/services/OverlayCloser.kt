package ni.devotion.floaty_chatheads.services

import android.os.Handler
import android.os.Looper

/**
 * Releases the overlay engine after a close. The overlay gets
 * onChatHeadClosed first, and the engine is released when it answers or
 * after [CLOSE_ACK_TIMEOUT_MS], whichever comes first, so the overlay's
 * cleanup code gets a chance to run.
 */
internal class OverlayCloser(
    private val engine: OverlayEngineManager,
    private val events: OverlayEvents,
) {
    private companion object {
        /** How long the overlay gets to handle onChatHeadClosed before its engine is released. */
        const val CLOSE_ACK_TIMEOUT_MS = 500L
    }

    /**
     * Tells the overlay that bubble [closedId] closed, then releases the
     * engine; with a positive [keepWarmMs] it is paused and kept for that
     * long instead of destroyed.
     */
    fun releaseEngine(closedId: String, keepWarmMs: Long) {
        val api = events.detach()
        val release = engine.detachEngine(keepWarmMs)
        val handler = Handler(Looper.getMainLooper())
        val finish = Runnable {
            handler.removeCallbacksAndMessages(null)
            try {
                release()
            } catch (_: Exception) { }
        }
        if (api == null) {
            finish.run()
            return
        }
        handler.postDelayed(finish, CLOSE_ACK_TIMEOUT_MS)
        try {
            api.onChatHeadClosed(closedId) { handler.post(finish) }
        } catch (_: Exception) {
            finish.run()
        }
    }
}
