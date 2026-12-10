package ni.devotion.floaty_chatheads.plugin

import android.util.Log
import ni.devotion.floaty_chatheads.services.ChatHeadIcons
import ni.devotion.floaty_chatheads.services.IconFrame
import ni.devotion.floaty_chatheads.services.IconFrameRenderer
import ni.devotion.floaty_chatheads.session.OverlaySession
import ni.devotion.floaty_chatheads.utils.FloatyLog

/**
 * Validates raw RGBA icon frames from Dart and hands them to
 * [ChatHeadIcons], which renders them off the main thread and shows them
 * on the bubble of the running overlay. Invalid frames are logged and
 * dropped.
 */
internal class IconFramePipeline {
    private val icons = ChatHeadIcons({ OverlaySession.settings.theme.bubbleShadowColor }) { id, bitmap ->
        OverlaySession.controller?.chatHeads?.updateChatHeadIcon(id, bitmap)
    }

    /** Shows one frame on bubble [id] and stops any loop of it. */
    fun showFrame(id: String, rgbaBytes: ByteArray, width: Long, height: Long) {
        if (!IconFrameRenderer.isValidFrame(width, height, rgbaBytes.size)) {
            Log.w(FloatyLog.TAG, "updateChatHeadIcon: invalid dimensions ${width}x$height (size=${rgbaBytes.size})")
            return
        }
        icons.showFrame(id, IconFrame(rgbaBytes, width.toInt(), height.toInt()))
    }

    /** Cycles [frames] on bubble [id]; an empty list stops the current loop. */
    fun startLoop(id: String, frames: List<ByteArray>, width: Long, height: Long, intervalMs: Long) {
        if (frames.any { !IconFrameRenderer.isValidFrame(width, height, it.size) }) {
            Log.w(FloatyLog.TAG, "setChatHeadIconLoop: invalid frames for ${width}x$height")
            return
        }
        icons.startLoop(id, frames.map { IconFrame(it, width.toInt(), height.toInt()) }, intervalMs)
    }

    fun remove(id: String) = icons.remove(id)

    fun clear() = icons.clear()
}
