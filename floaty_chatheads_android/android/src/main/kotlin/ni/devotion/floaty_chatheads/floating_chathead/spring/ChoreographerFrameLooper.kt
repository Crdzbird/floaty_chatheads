package ni.devotion.floaty_chatheads.floating_chathead.spring

import android.view.Choreographer

/**
 * [FrameLooper] on the main thread's [Choreographer]. A frame callback is
 * posted only while started. The elapsed time is measured when each frame
 * callback runs, starting from the call to [start].
 */
internal class ChoreographerFrameLooper(
    private val onFrame: (Double) -> Unit,
) : FrameLooper, Choreographer.FrameCallback {
    private val choreographer = Choreographer.getInstance()
    private var started = false
    private var lastNanos = 0L

    override fun start() {
        if (started) return
        started = true
        lastNanos = System.nanoTime()
        choreographer.postFrameCallback(this)
    }

    override fun stop() {
        started = false
        choreographer.removeFrameCallback(this)
    }

    override fun doFrame(frameTimeNanos: Long) {
        if (!started) return
        val now = System.nanoTime()
        val seconds = (now - lastNanos) / 1_000_000_000.0
        lastNanos = now
        onFrame(seconds)
        if (started) choreographer.postFrameCallback(this)
    }
}
