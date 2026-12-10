package ni.devotion.floaty_chatheads.floating_chathead

import ni.devotion.floaty_chatheads.floating_chathead.WindowManagerHelper.dpToPx

/** Sizes and distances of the bubbles and the close target, in px. */
internal object ChatHeadMetrics {
    val CHAT_HEAD_OUT_OF_SCREEN_X: Int = dpToPx(10f)
    val CHAT_HEAD_SIZE: Int = dpToPx(64f)
    val CHAT_HEAD_PADDING: Int = dpToPx(6f)
    val CHAT_HEAD_EXPANDED_PADDING: Int = dpToPx(4f)
    val CHAT_HEAD_EXPANDED_MARGIN_TOP: Float = dpToPx(4f).toFloat()
    val CLOSE_SIZE: Int = dpToPx(64f)
    val CLOSE_CAPTURE_DISTANCE: Int = dpToPx(100f)
    val CLOSE_ADDITIONAL_SIZE: Int = dpToPx(24f)

    /** Gap between the bottom edge and a bubble thrown down, or the row above the panel. */
    val BOTTOM_GAP: Int = dpToPx(25f)

    /** Finger travel in px before a touch becomes a drag. */
    const val CHAT_HEAD_DRAG_TOLERANCE: Float = 20f

    /** Square of the distance between two points. */
    fun distanceSquared(x1: Float, x2: Float, y1: Float, y2: Float): Float =
        (x1 - x2) * (x1 - x2) + (y1 - y2) * (y1 - y2)
}
