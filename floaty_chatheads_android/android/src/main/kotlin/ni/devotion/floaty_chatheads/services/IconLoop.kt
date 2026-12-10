package ni.devotion.floaty_chatheads.services

import android.graphics.Bitmap
import android.os.Handler
import android.os.Looper
import android.os.SystemClock

/**
 * Cycles pre-rendered icon [frames] on the main thread, handing one to
 * [show] every [intervalMs] until [stop]. Frames are scheduled against
 * the uptime clock, so a late frame does not delay the ones after it.
 * [start] and [stop] may be called from any thread.
 */
internal class IconLoop(
    private val frames: List<Bitmap>,
    private val intervalMs: Long,
    private val show: (Bitmap) -> Unit,
) {
    private val handler = Handler(Looper.getMainLooper())

    @Volatile private var stopped = false
    private var index = 0
    private var nextAt = 0L

    private val tick = object : Runnable {
        override fun run() {
            if (stopped || frames.isEmpty()) return
            show(frames[index])
            index = IconLoopTiming.nextIndex(index, frames.size)
            nextAt += intervalMs
            val now = SystemClock.uptimeMillis()
            if (nextAt <= now) nextAt = now + intervalMs
            handler.postAtTime(this, nextAt)
        }
    }

    /** Shows the first frame as soon as the main thread is free. */
    fun start() {
        handler.post {
            nextAt = SystemClock.uptimeMillis()
            tick.run()
        }
    }

    /** Stops the loop; the frame on screen stays until the icon changes. */
    fun stop() {
        stopped = true
        handler.removeCallbacksAndMessages(null)
    }
}
