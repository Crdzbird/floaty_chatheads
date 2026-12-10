package ni.devotion.floaty_chatheads.services

import android.graphics.Bitmap
import android.os.Handler
import android.os.Looper

/**
 * Turns raw RGBA icons from Dart into bubble bitmaps and shows them.
 *
 * [showFrame] and [startLoop] run on the Pigeon background task queue:
 * bitmaps are created there and only [show] is posted to the main thread.
 * Every call for an id stops that id's loop, and a loop still being
 * prepared when its id is updated, removed or cleared is dropped.
 */
internal class ChatHeadIcons(
    private val shadowColor: () -> Int,
    private val show: (String, Bitmap) -> Unit,
) {
    private val mainHandler = Handler(Looper.getMainLooper())
    private val lock = Any()
    private val renderers = HashMap<String, IconFrameRenderer>()
    private val loops = HashMap<String, IconLoop>()
    private val tokens = HashMap<String, Long>()
    private var nextToken = 0L

    /** Renders [frame] for bubble [id] and shows it, replacing any loop. */
    fun showFrame(id: String, frame: IconFrame) {
        synchronized(lock) { claim(id) }
        val renderer = synchronized(lock) { renderers[id] }
            ?: IconFrameRenderer(shadowColor()).also { created ->
                synchronized(lock) { renderers[id] = created }
            }
        renderer.render(frame)
        mainHandler.post { renderer.takeQueued()?.let { show(id, it) } }
    }

    /**
     * Renders [frames] once and cycles them on bubble [id] every
     * [intervalMs]. An empty [frames] only stops the current loop.
     */
    fun startLoop(id: String, frames: List<IconFrame>, intervalMs: Long) {
        val token = synchronized(lock) { claim(id) }
        if (frames.isEmpty()) return
        val renderer = IconFrameRenderer(shadowColor())
        val bitmaps = frames.map { renderer.renderStandalone(it) }
        val loop = IconLoop(bitmaps, IconLoopTiming.intervalMs(intervalMs)) { show(id, it) }
        synchronized(lock) {
            if (tokens[id] != token) return
            loops[id] = loop
        }
        loop.start()
    }

    /** Stops the loop of bubble [id] and forgets its renderer. */
    fun remove(id: String) {
        synchronized(lock) {
            loops.remove(id)?.stop()
            tokens.remove(id)
            renderers.remove(id)
        }
    }

    /** Stops every loop and drops every rendered bitmap. */
    fun clear() {
        synchronized(lock) {
            loops.values.forEach { it.stop() }
            loops.clear()
            tokens.clear()
            renderers.clear()
        }
    }

    private fun claim(id: String): Long {
        loops.remove(id)?.stop()
        nextToken += 1
        tokens[id] = nextToken
        return nextToken
    }
}
