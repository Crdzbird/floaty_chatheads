package ni.devotion.floaty_chatheads.floating_chathead

import ni.devotion.floaty_chatheads.utils.SnapEdge
import kotlin.math.abs

/**
 * Pure rules for where a bubble snaps: after a drag, after a collapse and
 * after the screen size changed. No state and no side effects.
 */
internal object ChatHeadSnapResolver {

    /**
     * Snap result: target X in px and whether the chathead lands on the
     * right edge of the screen.
     */
    data class Snap(val endX: Double, val onRight: Boolean)

    /** A bubble position and the side it rests on. */
    data class Snap2D(val x: Double, val y: Double, val onRight: Boolean)

    /**
     * Pixel offset from the screen edge for a snap [margin] in dp, using
     * [toPx] to convert dp. A negative margin hides part of the bubble
     * behind the edge; a positive one leaves a gap, so it is negated.
     */
    fun snapOffsetPx(margin: Float, toPx: (Float) -> Int): Int {
        if (margin < 0) return toPx(abs(margin))
        return -toPx(margin)
    }

    /** X of a bubble of [width] resting on the right or left edge of a [screenWidth] screen. */
    fun sideX(onRight: Boolean, width: Int, screenWidth: Int, offset: Int): Double {
        if (onRight) return screenWidth - width + offset.toDouble()
        return -offset.toDouble()
    }

    /**
     * Picks where a bubble of [width] at [currentX] snaps on a
     * [screenWidth] screen, given the edge [offset] from [snapOffsetPx]
     * and the configured [edge].
     */
    fun resolve(currentX: Double, width: Int, screenWidth: Int, offset: Int, edge: SnapEdge): Snap {
        val right = Snap(sideX(true, width, screenWidth, offset), onRight = true)
        val left = Snap(sideX(false, width, screenWidth, offset), onRight = false)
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
        if (edge != SnapEdge.NONE) {
            return Snap2D(sideX(onRight, width, screen.widthPixels, offset), newY, onRight)
        }
        val maxX = (screen.widthPixels - width).coerceAtLeast(0).toDouble()
        val newX = x.coerceIn(0.0, maxX)
        return Snap2D(newX, newY, newX + width / 2 >= screen.widthPixels / 2)
    }
}
