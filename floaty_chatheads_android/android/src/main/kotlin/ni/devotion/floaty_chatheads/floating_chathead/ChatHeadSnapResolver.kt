package ni.devotion.floaty_chatheads.floating_chathead

import ni.devotion.floaty_chatheads.utils.OverlayConfig
import ni.devotion.floaty_chatheads.utils.SnapEdge
import kotlin.math.abs

/**
 * Pure-math helpers for resolving where the chathead snaps after a
 * drag, based on [OverlayConfig.snapEdge] and
 * [OverlayConfig.snapMargin].
 *
 * No state, no side effects, so it is safe to call from any thread, though in
 * practice it is invoked from the UI thread inside ChatHeads.kt.
 */
internal object ChatHeadSnapResolver {

    /**
     * Snap result: target X in px and whether the chathead lands on the
     * right edge of the screen.
     */
    data class Snap(val endX: Double, val onRight: Boolean)

    /**
     * Pixel offset from the screen edge when snapped.
     *
     * Negative margins mean "partially hidden" (the bubble overlaps the
     * edge, matching the historical [ChatHeads.CHAT_HEAD_OUT_OF_SCREEN_X]
     * look). Positive margins are converted to a gap from the edge;
     * the math in [resolve] expects an inward push, so the returned
     * value is negated for positive inputs.
     */
    fun snapOffsetPx(): Int {
        val margin = OverlayConfig.snapMargin
        return if (margin < 0) {
            WindowManagerHelper.dpToPx(abs(margin))
        } else {
            -WindowManagerHelper.dpToPx(margin)
        }
    }

    /**
     * Picks the X position the chathead should snap to.
     *
     * @param currentX  current horizontal position of the chathead (px)
     * @param width     chathead width in px
     */
    fun resolve(currentX: Double, width: Int): Snap = resolve(
        currentX,
        width,
        WindowManagerHelper.getScreenSize().widthPixels,
        snapOffsetPx(),
        OverlayConfig.snapEdge,
    )

    /**
     * Pure form of [resolve] that takes the screen width, the edge offset
     * from [snapOffsetPx] and the snap edge explicitly.
     */
    fun resolve(currentX: Double, width: Int, screenWidth: Int, offset: Int, edge: SnapEdge): Snap {
        val right = Snap(screenWidth - width + offset.toDouble(), onRight = true)
        val left = Snap(-offset.toDouble(), onRight = false)
        return when (edge) {
            SnapEdge.LEFT -> left
            SnapEdge.RIGHT -> right
            SnapEdge.NONE -> Snap(currentX, onRight = currentX >= screenWidth / 2)
            SnapEdge.BOTH -> if (currentX + width / 2 >= screenWidth / 2) right else left
        }
    }

    /**
     * Where a resting bubble of [width] by [height] px at ([x], [y]) goes
     * when the screen becomes [screen]: back on its snapped side, or kept
     * inside the screen for [SnapEdge.NONE], and never above or below the
     * screen.
     */
    fun reflow(
        x: Double,
        y: Double,
        width: Int,
        height: Int,
        screen: ScreenSize,
        offset: Int,
        edge: SnapEdge,
        onRight: Boolean,
    ): Snap2D {
        val maxY = (screen.heightPixels - height).coerceAtLeast(0).toDouble()
        val newY = y.coerceIn(0.0, maxY)
        val sideEdge = if (onRight) SnapEdge.RIGHT else SnapEdge.LEFT
        if (edge != SnapEdge.NONE) {
            val snap = resolve(x, width, screen.widthPixels, offset, sideEdge)
            return Snap2D(snap.endX, newY, snap.onRight)
        }
        val maxX = (screen.widthPixels - width).coerceAtLeast(0).toDouble()
        val newX = x.coerceIn(0.0, maxX)
        return Snap2D(newX, newY, newX + width / 2 >= screen.widthPixels / 2)
    }

    /** A bubble position and the side it rests on. */
    data class Snap2D(val x: Double, val y: Double, val onRight: Boolean)
}
