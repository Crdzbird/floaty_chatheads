package ni.devotion.floaty_chatheads.floating_chathead

import android.annotation.SuppressLint
import android.graphics.Canvas
import android.graphics.PixelFormat
import android.graphics.Rect
import android.os.Build
import android.os.Bundle
import android.view.Choreographer
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import androidx.core.view.AccessibilityDelegateCompat
import androidx.core.view.ViewCompat
import androidx.core.view.accessibility.AccessibilityNodeInfoCompat

/**
 * Small touchable window that draws the collapsed bubble stack and
 * receives its touches.
 *
 * Android 12 and later clamp an untouchable overlay window to 80 percent
 * opacity. The full-screen [ChatHeads] window has to stay untouchable while
 * collapsed so taps reach the app below, so the collapsed bubbles are drawn
 * here instead: this window is touchable and only as large as the stack,
 * which keeps it fully opaque. [ChatHeads] moves it with the top bubble.
 * Its bounds are excluded from system gestures, so dragging a bubble that
 * sits on a screen edge does not trigger Back.
 *
 * Window moves are coalesced to at most one window manager update per
 * frame: [follow] only records the target, and the update is pushed by
 * [flush] after the springs advanced, or by a frame callback otherwise.
 *
 * Android leaves untouchable windows out of what TalkBack can reach, so
 * while collapsed this window is the bubble TalkBack reads: it carries the
 * top bubble's label, hint and actions.
 */
@SuppressLint("ViewConstructor")
internal class BubbleWindow(private val chatHeads: ChatHeads) : View(chatHeads.context) {
    val params = WindowManager.LayoutParams(
        ChatHead.WIDTH,
        ChatHead.HEIGHT,
        WindowManagerHelper.getLayoutFlag(),
        WindowManager.LayoutParams.FLAG_HARDWARE_ACCELERATED or
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
            WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS or
            WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE,
        PixelFormat.TRANSLUCENT,
    ).apply { gravity = Gravity.START or Gravity.TOP }

    private var layoutPending = false
    private var drawnCount = -1
    private var drawnOnRight = false
    private val layoutFrame = Choreographer.FrameCallback {
        layoutPending = false
        apply()
    }

    init {
        importantForAccessibility = IMPORTANT_FOR_ACCESSIBILITY_YES
        ViewCompat.setAccessibilityDelegate(this, object : AccessibilityDelegateCompat() {
            override fun onInitializeAccessibilityNodeInfo(host: View, info: AccessibilityNodeInfoCompat) {
                super.onInitializeAccessibilityNodeInfo(host, info)
                chatHeads.topChatHead?.describeActions(info)
            }

            override fun performAccessibilityAction(host: View, action: Int, args: Bundle?): Boolean =
                chatHeads.topChatHead?.performBubbleAction(action) == true ||
                    super.performAccessibilityAction(host, action, args)
        })
    }

    /**
     * Moves and resizes the window onto the stack led by [top]. The move
     * is pushed at most once per frame. The window is redrawn only when
     * [contentChanged] or the stack's size or side changed.
     */
    fun follow(top: ChatHead, count: Int, onRight: Boolean, contentChanged: Boolean) {
        val spread = (count - 1).coerceAtLeast(0) * ChatHeadMetrics.CHAT_HEAD_PADDING
        val x = top.x.toInt() - if (onRight) 0 else spread
        val y = top.y.toInt()
        val width = ChatHead.WIDTH + spread
        if (x != params.x || y != params.y || width != params.width) {
            params.x = x
            params.y = y
            params.width = width
            scheduleLayout()
        }
        if (contentChanged || count != drawnCount || onRight != drawnOnRight) {
            drawnCount = count
            drawnOnRight = onRight
            invalidate()
        }
        if (contentDescription != top.contentDescription) contentDescription = top.contentDescription
    }

    /** Pushes a pending move now. Called once per frame after the springs advanced. */
    fun flush() {
        if (layoutPending) apply()
    }

    private fun scheduleLayout() {
        if (layoutPending) return
        layoutPending = true
        Choreographer.getInstance().postFrameCallback(layoutFrame)
    }

    /** Pushes [params] to the window manager now, replacing any pending move. */
    fun apply() {
        cancelPendingLayout()
        if (parent == null) return
        chatHeads.host.windowManager?.updateViewLayout(this, params)
    }

    /** Drops a pending move; called before the window is removed. */
    fun release() {
        cancelPendingLayout()
    }

    private fun cancelPendingLayout() {
        if (!layoutPending) return
        layoutPending = false
        Choreographer.getInstance().removeFrameCallback(layoutFrame)
    }

    override fun onLayout(changed: Boolean, left: Int, top: Int, right: Int, bottom: Int) {
        super.onLayout(changed, left, top, right, bottom)
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return
        systemGestureExclusionRects = listOf(Rect(0, 0, width, height))
    }

    override fun onDraw(canvas: Canvas) {
        if (chatHeads.expanded) return
        val heads = chatHeads.heads
        val count = heads.size
        val top = chatHeads.topChatHead ?: return
        val padding = ChatHeadMetrics.CHAT_HEAD_PADDING
        heads.forEachIndexed { index, head ->
            if (head !== top) drawHead(canvas, head, stackX(index, count, padding))
        }
        drawHead(canvas, top, stackX(count - 1, count, padding))
    }

    private fun stackX(index: Int, count: Int, padding: Int): Float {
        val depth = count - 1 - index
        if (chatHeads.state.onRight) return (depth * padding).toFloat()
        return ((count - 1 - depth) * padding).toFloat()
    }

    private fun drawHead(canvas: Canvas, head: ChatHead, left: Float) {
        if (head.visibility != VISIBLE || head.alpha <= 0f) return
        val w = ChatHead.WIDTH.toFloat()
        val h = ChatHead.HEIGHT.toFloat()
        val saved = canvas.save()
        canvas.translate(left, 0f)
        canvas.clipRect(0f, 0f, w, h)
        canvas.scale(head.scaleX, head.scaleY, w / 2f, h / 2f)
        if (head.alpha < 1f) {
            canvas.saveLayerAlpha(0f, 0f, w, h, (head.alpha * 255).toInt())
        }
        head.drawBubble(canvas)
        canvas.restoreToCount(saved)
    }
}
