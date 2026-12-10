package ni.devotion.floaty_chatheads.floating_chathead

import ni.devotion.floaty_chatheads.floating_chathead.ChatHeadMetrics.CHAT_HEAD_OUT_OF_SCREEN_X
import ni.devotion.floaty_chatheads.floating_chathead.spring.Spring
import kotlin.math.abs

/**
 * Settles a released bubble: limits its vertical speed when it is thrown
 * past an edge and snaps it back onto the screen once it leaves it.
 */
internal class ThrowSettler(private val root: ChatHeads) {
    private companion object {
        /** Hard clamp applied to Y velocity when the bubble leaves the screen. */
        const val EDGE_Y_VELOCITY_CLAMP = 3000.0

        /** Soft clamp applied to Y velocity near the vertical bounds. */
        const val SOFT_Y_VELOCITY_CLAMP = 500.0
    }

    private val state = root.state

    /** Called for every update of a spring of [head] after a release. */
    fun onSpringUpdate(head: ChatHead, spring: Spring) {
        if (!state.wasMoving) return
        clampVelocity(head, root.screenSize().widthPixels)
        if (state.moving) return
        if (spring === head.springX) settleX(head)
        if (spring === head.springY) settleY(head)
    }

    private fun clampVelocity(head: ChatHead, screenWidth: Int) {
        val x = head.springX.currentValue
        val pastRight = x > screenWidth - head.width + CHAT_HEAD_OUT_OF_SCREEN_X / 2
        val pastLeft = x < -CHAT_HEAD_OUT_OF_SCREEN_X / 2
        val throwX = state.releaseVelocityX
        val throwY = state.releaseVelocityY
        val fastY = abs(head.springY.velocity) > EDGE_Y_VELOCITY_CLAMP
        if (fastY && (pastRight || pastLeft) && abs(throwX) > EDGE_Y_VELOCITY_CLAMP) {
            head.springY.velocity = EDGE_Y_VELOCITY_CLAMP * if (throwY < 0) -1 else 1
        }
        val thrownOut = pastLeft && throwX < -EDGE_Y_VELOCITY_CLAMP || pastRight
        if (thrownOut && abs(throwY) < abs(throwX)) head.springY.velocity = 0.0
        if (abs(head.springY.velocity) <= SOFT_Y_VELOCITY_CLAMP) return
        if (head.springY.currentValue < 0) {
            head.springY.velocity = -SOFT_Y_VELOCITY_CLAMP
            return
        }
        if (head.springY.currentValue > root.bounds.height()) head.springY.velocity = SOFT_Y_VELOCITY_CLAMP
    }

    private fun settleX(head: ChatHead) {
        val x = head.springX.currentValue
        val velocity = head.springX.velocity
        val leavingRight = x + head.width > root.screenSize().widthPixels && velocity > 0
        val leavingLeft = x < 0 && velocity < 0
        if (!leavingRight && !leavingLeft) return
        head.springX.springConfig = SpringConfigs.NOT_DRAGGING
        root.snapToEdge(head)
        state.positionDirty = true
    }

    private fun settleY(head: ChatHead) {
        val y = head.springY.currentValue
        val bottom = root.bounds.height()
        if (y + head.height > bottom && head.springY.velocity > 0) {
            head.springY.springConfig = SpringConfigs.NOT_DRAGGING
            head.springY.endValue = bottom - head.height.toDouble() - ChatHeadMetrics.BOTTOM_GAP
            return
        }
        if (y < 0 && head.springY.velocity < 0) {
            head.springY.springConfig = SpringConfigs.NOT_DRAGGING
            head.springY.endValue = 0.0
        }
    }
}
