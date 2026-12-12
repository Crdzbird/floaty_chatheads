package ni.devotion.floaty_chatheads.floating_chathead

import android.os.Handler
import android.view.View
import ni.devotion.floaty_chatheads.floating_chathead.ChatHeadMetrics.CLOSE_ADDITIONAL_SIZE
import ni.devotion.floaty_chatheads.floating_chathead.ChatHeadMetrics.CLOSE_CAPTURE_DISTANCE
import ni.devotion.floaty_chatheads.floating_chathead.ChatHeadMetrics.CLOSE_SIZE
import ni.devotion.floaty_chatheads.floating_chathead.ChatHeadMetrics.distanceSquared
import ni.devotion.floaty_chatheads.floating_chathead.WindowManagerHelper.dpToPx
import kotlin.math.max

/**
 * Drag to close: moves the [close] target with the finger, captures the
 * top bubble when it comes near, and dismisses the overlay when a
 * captured bubble is released.
 */
internal class CloseCapture(
    private val root: ChatHeads,
    private val close: CloseTarget,
    private val handler: Handler,
) {
    private companion object {
        const val CLOSE_DELAY_MS = 200L
        const val HIDE_DELAY_MS = 300L
        const val MOVING_OUT_OF_CLOSE_MS = 100L
    }

    private val state = root.state
    private val captureDistanceSquared = CLOSE_CAPTURE_DISTANCE * CLOSE_CAPTURE_DISTANCE

    /**
     * Follows a drag of [top] with the finger at ([touchX], [touchY]) in
     * overlay coordinates. Captures [top] near the target, lets it go
     * towards ([dragX], [dragY]) when pulled away, and otherwise moves it
     * with the finger.
     */
    fun onDrag(top: ChatHead, touchX: Float, touchY: Float, dragX: Double, dragY: Double) {
        val overlayWidth = root.bounds.width()
        val overlayHeight = root.bounds.height()
        close.springX.endValue = (overlayWidth / 2) +
            (((touchX + top.width / 2) / 7) - overlayWidth / 2 / 7) - close.width.toDouble() / 2
        close.springY.endValue = (overlayHeight - CLOSE_SIZE) +
            max(((touchY + close.height / 2) / 10) - overlayHeight / 10, -dpToPx(30f).toFloat()) -
            dpToPx(60f).toDouble()
        val closeCenterX = close.x + close.width / 2
        val closeCenterY = close.y + close.height / 2
        if (distanceSquared(closeCenterX, touchX, closeCenterY, touchY) < captureDistanceSquared) {
            top.springX.springConfig = SpringConfigs.CAPTURING
            top.springY.springConfig = SpringConfigs.CAPTURING
            close.springScale.endValue = CLOSE_ADDITIONAL_SIZE.toDouble()
            if (!state.captured) close.announceForAccessibility(close.contentDescription)
            state.captured = true
            return
        }
        if (state.captured) {
            top.springX.springConfig = SpringConfigs.CAPTURING
            top.springY.springConfig = SpringConfigs.CAPTURING
            close.springScale.endValue = 0.0
            top.springX.endValue = dragX
            top.springY.endValue = dragY
            state.captured = false
            state.movingOutOfClose = true
            handler.postDelayed({ state.movingOutOfClose = false }, MOVING_OUT_OF_CLOSE_MS)
            return
        }
        if (state.movingOutOfClose) return
        top.springX.springConfig = SpringConfigs.DRAGGING
        top.springY.springConfig = SpringConfigs.DRAGGING
        top.springX.currentValue = dragX
        top.springY.currentValue = dragY
    }

    /** Hides the target shortly after a release and dismisses a captured bubble. */
    fun onRelease() {
        handler.postDelayed({
            close.hide()
            if (state.captured) dismiss(closed = true)
        }, CLOSE_DELAY_MS)
    }

    /** Captures [top] when its springs carry it onto the visible target. */
    fun captureIfNear(top: ChatHead) {
        if (state.moving || state.captured || close.visibility != View.VISIBLE) return
        val x = top.springX.currentValue.toFloat()
        val y = top.springY.currentValue.toFloat()
        if (distanceSquared(close.x, x, close.y, y) >= captureDistanceSquared) return
        top.springX.springConfig = SpringConfigs.CAPTURING
        top.springY.springConfig = SpringConfigs.CAPTURING
        top.springX.endValue = close.springX.endValue
        top.springY.endValue = close.springY.endValue
        handler.postDelayed({ dismiss(closed = false) }, HIDE_DELAY_MS)
        state.captured = true
    }

    /** Hides the target and parks the top bubble; with [closed] the overlay is closed. */
    fun dismiss(closed: Boolean) {
        close.hide()
        handler.postDelayed({
            root.topChatHead?.let {
                it.springY.currentValue = 0.0
                it.springX.currentValue = 0.0
            }
            if (closed) root.host.onAllChatHeadsClosed()
        }, HIDE_DELAY_MS)
    }
}
