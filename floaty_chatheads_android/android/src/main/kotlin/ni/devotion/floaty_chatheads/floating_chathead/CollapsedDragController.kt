package ni.devotion.floaty_chatheads.floating_chathead

import android.view.MotionEvent
import android.view.VelocityTracker
import android.view.View
import ni.devotion.floaty_chatheads.floating_chathead.ChatHeadMetrics.CHAT_HEAD_DRAG_TOLERANCE
import ni.devotion.floaty_chatheads.floating_chathead.ChatHeadMetrics.CHAT_HEAD_OUT_OF_SCREEN_X
import ni.devotion.floaty_chatheads.floating_chathead.ChatHeadMetrics.distanceSquared
import ni.devotion.floaty_chatheads.utils.FloatyLog
import kotlin.math.abs

/**
 * Touch handling of the collapsed bubble window: a tap expands, a drag
 * moves the stack and can drop it on the close target, and a release
 * throws or snaps the bubble to an edge. The expanded row is handled by
 * [ChatHead.onTouch] instead; the window flags make the two exclusive.
 */
internal class CollapsedDragController(private val root: ChatHeads) : View.OnTouchListener {
    private companion object {
        /** Units passed to [VelocityTracker.computeCurrentVelocity]: px per second. */
        const val VELOCITY_UNITS_PX_PER_SECOND = 1000

        /** Factor from px per second to the velocity scale the springs were tuned with. */
        const val SPRING_VELOCITY_SCALE = 2.0

        /** Scaled vertical velocity above which the bubble keeps its Y momentum on snap. */
        const val DIRECTIONAL_SNAP_VELOCITY = 20.0

        const val DRAG_TOLERANCE_SQUARED = CHAT_HEAD_DRAG_TOLERANCE * CHAT_HEAD_DRAG_TOLERANCE
    }

    private val state = root.state
    private var initialX = 0f
    private var initialTouchX = 0f
    private var initialTouchY = 0f
    private var velocityTracker: VelocityTracker? = null
    private val windowOrigin = IntArray(2)

    override fun onTouch(v: View?, event: MotionEvent?): Boolean {
        val top = root.topChatHead ?: return true
        if (event == null) return true
        when (event.actionMasked) {
            MotionEvent.ACTION_DOWN -> onDown(top, event)
            MotionEvent.ACTION_UP -> onUp(top, event)
            MotionEvent.ACTION_CANCEL -> cancel(top)
            MotionEvent.ACTION_MOVE -> onMove(top, event)
        }
        return true
    }

    private fun onDown(top: ChatHead, event: MotionEvent) {
        initialX = top.springX.currentValue.toFloat()
        state.initialY = top.springY.currentValue.toFloat()
        initialTouchX = event.rawX
        initialTouchY = event.rawY
        state.wasMoving = false
        state.collapsing = false
        state.blockAnim = false
        top.scaleX = 0.9f
        top.scaleY = 0.9f
        top.springX.springConfig = SpringConfigs.DRAGGING
        top.springY.springConfig = SpringConfigs.DRAGGING
        top.springX.setAtRest()
        top.springY.setAtRest()
        velocityTracker?.clear() ?: run { velocityTracker = VelocityTracker.obtain() }
        trackVelocity(event)
    }

    private fun onMove(top: ChatHead, event: MotionEvent) {
        root.getLocationOnScreen(windowOrigin)
        val touchX = event.rawX - windowOrigin[0]
        val touchY = event.rawY - windowOrigin[1]
        if (distanceSquared(initialTouchX, event.rawX, initialTouchY, event.rawY) > DRAG_TOLERANCE_SQUARED) {
            if (!state.moving) startDrag(top)
            state.moving = true
        }
        trackVelocity(event)
        if (!state.moving) return
        val dragX = initialX + (event.rawX - initialTouchX).toDouble()
        val dragY = state.initialY + (event.rawY - initialTouchY).toDouble()
        root.closeCapture.onDrag(top, touchX, touchY, dragX, dragY)
    }

    private fun startDrag(top: ChatHead) {
        root.idle.wake()
        root.closeTarget.show()
        root.announceForAccessibility(root.host.settings.semantics.dragAnnouncement)
        root.host.onChatHeadDragStart(top.id, top.springX.currentValue, top.springY.currentValue)
    }

    private fun onUp(top: ChatHead, event: MotionEvent) {
        if (state.moving) state.wasMoving = true
        root.closeCapture.onRelease()
        if (state.captured) return
        if (!state.moving) {
            FloatyLog.d { "EXPAND: tap, expanded=${state.expanded}, heads=${root.heads.size}" }
            if (!state.expanded) root.performExpand()
        } else if (!state.expanded) {
            state.moving = false
            state.positionDirty = true
            val tracker = velocityTracker ?: return
            trackVelocity(event)
            tracker.computeCurrentVelocity(VELOCITY_UNITS_PX_PER_SECOND)
            val xVelocity = tracker.xVelocity * SPRING_VELOCITY_SCALE
            val yVelocity = tracker.yVelocity * SPRING_VELOCITY_SCALE
            tracker.recycle()
            velocityTracker = null
            root.host.onChatHeadDragEnd(top.id, top.springX.currentValue, top.springY.currentValue)
            release(top, xVelocity, yVelocity)
        }
        top.scaleX = 1f
        top.scaleY = 1f
    }

    /** Throws [top] with the release velocities, or snaps it when it was not flung. */
    private fun release(top: ChatHead, xVelocity: Double, yVelocity: Double) {
        if (!FlingVelocity.isFling(xVelocity)) {
            top.springX.springConfig = SpringConfigs.NOT_DRAGGING
            val keepY = abs(yVelocity) > DIRECTIONAL_SNAP_VELOCITY
            if (!keepY) top.springY.springConfig = SpringConfigs.NOT_DRAGGING
            root.snapToEdge(top)
            if (!keepY) top.springY.endValue = top.y.toDouble()
        }
        top.springX.velocity = FlingVelocity.resolve(
            xVelocity,
            top.springX.currentValue,
            top.width,
            root.screenSize().widthPixels,
            CHAT_HEAD_OUT_OF_SCREEN_X,
            SpringConfigs.DRAGGING.friction,
        )
        state.releaseVelocityX = top.springX.velocity
        state.releaseVelocityY = top.springY.velocity
        top.springY.velocity = yVelocity
    }

    /**
     * Cancels a drag without a fling: restores the scale and spring
     * configs, hides the close target and snaps the bubble to an edge.
     */
    private fun cancel(top: ChatHead) {
        val wasDragging = state.moving
        state.moving = false
        state.captured = false
        velocityTracker?.recycle()
        velocityTracker = null
        root.closeTarget.springScale.endValue = 0.0
        root.closeTarget.hide()
        top.scaleX = 1f
        top.scaleY = 1f
        top.springX.springConfig = SpringConfigs.NOT_DRAGGING
        top.springY.springConfig = SpringConfigs.NOT_DRAGGING
        if (!wasDragging || state.expanded) return
        state.wasMoving = true
        root.snapToEdge(top)
        top.springY.endValue = top.y.toDouble()
        state.positionDirty = true
        root.host.onChatHeadDragEnd(top.id, top.springX.currentValue, top.springY.currentValue)
    }

    /** Feeds [event] to the tracker in screen coordinates, since the bubble window moves with the finger. */
    private fun trackVelocity(event: MotionEvent) {
        val screenEvent = MotionEvent.obtain(event)
        screenEvent.setLocation(event.rawX, event.rawY)
        velocityTracker?.addMovement(screenEvent)
        screenEvent.recycle()
    }
}
