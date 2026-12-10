package ni.devotion.floaty_chatheads.floating_chathead

import android.graphics.PixelFormat
import android.view.Gravity
import android.view.WindowManager
import android.view.WindowManager.LayoutParams.FLAG_DIM_BEHIND
import android.view.WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE
import android.view.WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE
import android.view.WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL

/**
 * Adds and removes the two overlay windows and routes touches between
 * them: while expanded the full-screen [root] is touchable, dimmed and
 * focusable and the [bubble] window is muted; while collapsed the reverse.
 */
internal class WindowRouter(
    private val root: ChatHeads,
    private val bubble: BubbleWindow,
    private val host: ChatHeadsHost,
) {
    private val params = WindowManager.LayoutParams(
        WindowManager.LayoutParams.MATCH_PARENT,
        WindowManager.LayoutParams.MATCH_PARENT,
        WindowManagerHelper.getLayoutFlag(),
        WindowManager.LayoutParams.FLAG_HARDWARE_ACCELERATED or FLAG_NOT_FOCUSABLE or
            WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS or FLAG_NOT_TOUCHABLE,
        PixelFormat.TRANSLUCENT,
    ).apply {
        gravity = Gravity.START or Gravity.TOP
        dimAmount = 0.7f
    }

    /** Adds the bubble window, then the full-screen root above it. */
    fun attach() {
        host.windowManager?.addView(bubble, bubble.params)
        host.windowManager?.addView(root, params)
    }

    /** Lets the bubble window receive touches. */
    fun enableBubbleTouch() {
        bubble.params.flags = bubble.params.flags and FLAG_NOT_TOUCHABLE.inv()
        bubble.apply()
    }

    /** Routes touches for the [expanded] or collapsed state. */
    fun route(expanded: Boolean) {
        val wm = host.windowManager ?: return
        val bubbleParams = bubble.params
        bubbleParams.flags = if (expanded) {
            bubbleParams.flags or FLAG_NOT_TOUCHABLE
        } else {
            bubbleParams.flags and FLAG_NOT_TOUCHABLE.inv()
        }
        bubble.apply()
        params.flags = if (expanded) {
            (params.flags and FLAG_NOT_TOUCHABLE.inv()) or FLAG_DIM_BEHIND or
                FLAG_NOT_TOUCH_MODAL and FLAG_NOT_FOCUSABLE.inv()
        } else {
            ((params.flags or FLAG_NOT_TOUCHABLE) and FLAG_DIM_BEHIND.inv()) and
                FLAG_NOT_TOUCH_MODAL.inv() or FLAG_NOT_FOCUSABLE
        }
        wm.updateViewLayout(root, params)
    }

    /** Drops a pending bubble move and removes the bubble window. */
    fun detachBubble() {
        bubble.release()
        try {
            host.windowManager?.removeView(bubble)
        } catch (_: Exception) {
        }
    }
}
