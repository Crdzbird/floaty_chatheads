package ni.devotion.floaty_chatheads.floating_chathead

import kotlin.math.max
import kotlin.math.min

/**
 * Pure rules for the horizontal velocity a collapsed bubble gets when it
 * is released. Velocities are in the scale the springs were tuned with.
 */
internal object FlingVelocity {
    /** Scaled horizontal velocity beyond which a release is a fling. */
    const val THRESHOLD = 3500.0

    private const val CAP_MARGIN = 5000.0
    private const val TARGET_MARGIN = 500.0

    /** True when a release with [xVelocity] throws the bubble to an edge. */
    fun isFling(xVelocity: Double): Boolean = xVelocity < -THRESHOLD || xVelocity > THRESHOLD

    /**
     * The spring velocity for a release at [x] with [xVelocity]. A fling
     * is bounded so a bubble of [width] lands [outOfScreen] px past the
     * edge of a [screenWidth] screen given the spring [friction]; any
     * other release gives no horizontal velocity.
     */
    fun resolve(
        xVelocity: Double,
        x: Double,
        width: Int,
        screenWidth: Int,
        outOfScreen: Int,
        friction: Double,
    ): Double {
        var velocity = xVelocity
        var cap = 0.0
        if (xVelocity < -THRESHOLD) {
            val target = (-x - outOfScreen) * friction
            cap = target - CAP_MARGIN
            if (velocity > cap) velocity = target - TARGET_MARGIN
        } else if (xVelocity > THRESHOLD) {
            val target = (screenWidth - x - width + outOfScreen) * friction
            cap = target + CAP_MARGIN
            if (cap > velocity) velocity = target + TARGET_MARGIN
        }
        if (velocity < 0) return max(velocity, cap)
        return min(velocity, cap)
    }
}
