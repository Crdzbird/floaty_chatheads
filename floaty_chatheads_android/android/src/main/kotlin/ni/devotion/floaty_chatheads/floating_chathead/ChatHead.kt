package ni.devotion.floaty_chatheads.floating_chathead

import android.annotation.SuppressLint
import android.graphics.Bitmap
import android.graphics.BitmapFactory.Options
import android.graphics.BitmapFactory.decodeResource
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.PixelFormat
import android.graphics.Typeface
import android.os.Bundle
import android.view.Gravity
import android.view.MotionEvent
import android.view.View
import android.view.WindowManager
import androidx.core.view.ViewCompat
import androidx.core.view.accessibility.AccessibilityNodeInfoCompat
import ni.devotion.floaty_chatheads.floating_chathead.spring.SimpleSpringListener
import ni.devotion.floaty_chatheads.floating_chathead.spring.Spring
import ni.devotion.floaty_chatheads.floating_chathead.spring.SpringListener
import ni.devotion.floaty_chatheads.R
import ni.devotion.floaty_chatheads.utils.ImageHelper
import ni.devotion.floaty_chatheads.floating_chathead.ChatHeadMetrics.CHAT_HEAD_DRAG_TOLERANCE
import ni.devotion.floaty_chatheads.floating_chathead.ChatHeadMetrics.CHAT_HEAD_SIZE
import ni.devotion.floaty_chatheads.floating_chathead.ChatHeadMetrics.distanceSquared
import kotlin.math.hypot

/**
 * A single chathead bubble.
 *
 * ## Gesture role vs [ChatHeads]
 *
 * Touch handling for the overlay is **split deliberately** between two
 * classes; they are complementary, not duplicates:
 *
 * - [CollapsedDragController] is wired through the [BubbleWindow] and
 *   handles the **collapsed** state: dragging the single bubble around
 *   the screen, velocity throwing, drag-to-close capture, and
 *   snap-to-edge resolution.
 * - [onTouch] (this class) handles the **expanded multi-chathead row**:
 *   tapping an individual bubble to switch active selection, collapsing
 *   when the active bubble is tapped again, and pulling a single bubble
 *   out of the row mid-drag.
 *
 * The two paths cannot fire simultaneously because the underlying
 * `WindowManager` window flags toggle `FLAG_NOT_TOUCHABLE` on the
 * inactive one when expand/collapse transitions occur.
 *
 * While collapsed this view stays laid out for its springs and
 * accessibility but draws nothing: [BubbleWindow] draws it at full opacity.
 */
@SuppressLint("ViewConstructor")
internal class ChatHead(
    private val chatHeads: ChatHeads,
    val id: String = "default",
    private var iconBitmap: Bitmap? = null,
    private val label: String? = null,
) : View(chatHeads.context), View.OnTouchListener, SpringListener {
    companion object {
        /** Width of a bubble view in px, including its shadow. */
        val WIDTH: Int = CHAT_HEAD_SIZE + 15

        /** Height of a bubble view in px, including its shadow and badge. */
        val HEIGHT: Int = CHAT_HEAD_SIZE + 30
    }

    /** False until construction finishes, so early View callbacks are ignored. */
    private var ready = false

    var isTop: Boolean = false
    var isActive: Boolean = false

    /** Badge count; 0 means hidden. */
    var badgeCount: Int = 0
        set(value) {
            field = value
            updateAccessibilityDescription()
            invalidate()
        }

    private val badgePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = chatHeads.host.settings.theme.badgeColor
        style = Paint.Style.FILL
    }

    private val badgeTextPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = chatHeads.host.settings.theme.badgeTextColor
        textSize = WindowManagerHelper.dpToPx(10f).toFloat()
        typeface = Typeface.DEFAULT_BOLD
        textAlign = Paint.Align.CENTER
    }

    private val borderPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.STROKE
    }

    /** Cached circular+shadow bitmap, recomputed only when icon source changes. */
    private var processedIcon: Bitmap? = null
    /** The raw source bitmap that [processedIcon] was built from. */
    private var processedIconSource: Bitmap? = null
    /** True when [processedIcon] was built here, so this view may recycle it. */
    private var processedIconOwned = false

    /** Built-in bubble icon, decoded once at its native size. */
    private val defaultIcon: Bitmap by lazy {
        decodeResource(context.resources, R.drawable.bot, Options().apply { inScaled = false })
    }

    var params: WindowManager.LayoutParams = WindowManager.LayoutParams(
        WindowManager.LayoutParams.WRAP_CONTENT,
        WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManagerHelper.getLayoutFlag(),
        0,
        PixelFormat.TRANSLUCENT
    )
    var springX: Spring = chatHeads.springSystem.createSpring()
    var springY: Spring = chatHeads.springSystem.createSpring()
    val paint = Paint()
    private var initialX = 0.0f
    private var initialY = 0.0f
    private var initialTouchX = 0.0f
    private var initialTouchY = 0.0f
    private var moving = false
    override fun onSpringEndStateChange(spring: Spring) {}

    override fun onSpringAtRest(spring: Spring) {
        if (ready) chatHeads.onHeadAtRest(this)
    }

    override fun onSpringActivate(spring: Spring) {}

    init {
        params.gravity = Gravity.TOP or Gravity.START
        params.x = 0
        params.y = 0
        params.width = WIDTH
        params.height = HEIGHT
        springX.addListener(object : SimpleSpringListener() {
            override fun onSpringUpdate(spring: Spring) {
                x = spring.currentValue.toFloat()
            }
        })
        springX.springConfig = SpringConfigs.NOT_DRAGGING
        springX.addListener(this)
        springY.addListener(object : SimpleSpringListener() {
            override fun onSpringUpdate(spring: Spring) {
                y = spring.currentValue.toFloat()
            }
        })
        springY.springConfig = SpringConfigs.NOT_DRAGGING
        springY.addListener(this)
        this.setLayerType(LAYER_TYPE_HARDWARE, paint)
        chatHeads.addView(this, params)
        this.setOnTouchListener(this)

        importantForAccessibility = IMPORTANT_FOR_ACCESSIBILITY_YES
        updateAccessibilityDescription()
        ViewCompat.setAccessibilityDelegate(this, object : androidx.core.view.AccessibilityDelegateCompat() {
            override fun onInitializeAccessibilityNodeInfo(host: View, info: AccessibilityNodeInfoCompat) {
                super.onInitializeAccessibilityNodeInfo(host, info)
                describeActions(info)
            }

            override fun performAccessibilityAction(host: View, action: Int, args: Bundle?): Boolean =
                performBubbleAction(action) || super.performAccessibilityAction(host, action, args)
        })
        ready = true
    }

    override fun setTranslationX(translationX: Float) {
        super.setTranslationX(translationX)
        notifyMoved()
    }

    override fun setTranslationY(translationY: Float) {
        super.setTranslationY(translationY)
        notifyMoved()
    }

    override fun setScaleX(scaleX: Float) {
        super.setScaleX(scaleX)
        notifyChanged()
    }

    override fun setScaleY(scaleY: Float) {
        super.setScaleY(scaleY)
        notifyChanged()
    }

    override fun setAlpha(alpha: Float) {
        super.setAlpha(alpha)
        notifyChanged()
    }

    override fun invalidate() {
        super.invalidate()
        notifyChanged()
    }

    private fun notifyMoved() {
        if (ready) chatHeads.onBubbleChanged(contentChanged = false)
    }

    private fun notifyChanged() {
        if (ready) chatHeads.onBubbleChanged(contentChanged = true)
    }

    /** Destroys both position springs; the view must not move afterwards. */
    fun destroySprings() {
        springX.destroy()
        springY.destroy()
    }

    private fun updateAccessibilityDescription() {
        contentDescription = chatHeads.host.settings.semantics.bubbleDescription(id, label, badgeCount)
    }

    override fun onSpringUpdate(spring: Spring) {
        if (spring !== this.springX && spring !== this.springY) return
        val totalVelocity = hypot(springX.velocity, springY.velocity).toInt()
        chatHeads.onSpringUpdate(this, spring, totalVelocity)
    }

    /** Shows a circular, shadowed frame produced by the icon renderer.
     *  The renderer owns and reuses [processed], so it is never recycled
     *  here. Called on the main thread. */
    fun updateIcon(processed: Bitmap) {
        val previous = processedIcon
        val previousOwned = processedIconOwned
        processedIcon = processed
        processedIconSource = processed
        processedIconOwned = false
        iconBitmap = processed
        invalidate()
        if (previousOwned && previous !== processed) previous?.takeIf { !it.isRecycled }?.recycle()
    }

    /** Returns a circular+shadow bitmap, cached to avoid allocations in onDraw. */
    private fun getProcessedIcon(): Bitmap {
        val source = iconBitmap ?: chatHeads.host.icons.bubble ?: defaultIcon
        val cached = processedIcon
        if (cached != null && source === processedIconSource) return cached
        val shadow = chatHeads.host.settings.theme.bubbleShadowColor
        val built = ImageHelper.addShadow(ImageHelper.getCircularBitmap(source), shadow)
        if (processedIconOwned) cached?.takeIf { !it.isRecycled }?.recycle()
        processedIcon = built
        processedIconSource = source
        processedIconOwned = true
        return built
    }

    override fun onDraw(canvas: Canvas) {
        if (chatHeads.expanded) drawBubble(canvas)
    }

    /** Draws the icon, border and badge with the bubble's top left at the origin. */
    fun drawBubble(canvas: Canvas) {
        val processed = getProcessedIcon()
        canvas.drawBitmap(processed, 0f, 0f, paint)

        val theme = chatHeads.host.settings.theme
        val borderColor = theme.bubbleBorderColor
        val borderWidth = theme.bubbleBorderWidth
        if (borderColor != null && borderWidth > 0f) {
            borderPaint.color = borderColor
            borderPaint.strokeWidth = WindowManagerHelper.dpToPx(borderWidth).toFloat()
            val cx = processed.width / 2f
            val cy = processed.height / 2f
            val radius = CHAT_HEAD_SIZE / 2f
            canvas.drawCircle(cx, cy, radius, borderPaint)
        }

        if (badgeCount > 0) {
            badgePaint.color = theme.badgeColor
            badgeTextPaint.color = theme.badgeTextColor

            val badgeRadius = WindowManagerHelper.dpToPx(9f).toFloat()
            val badgeText = if (badgeCount > 99) "99+" else badgeCount.toString()
            val cx = WIDTH - badgeRadius - WindowManagerHelper.dpToPx(4f)
            val cy = badgeRadius + WindowManagerHelper.dpToPx(2f)
            val textWidth = badgeTextPaint.measureText(badgeText)
            val pillHalfWidth = (textWidth / 2 + WindowManagerHelper.dpToPx(4f)).coerceAtLeast(badgeRadius)
            canvas.drawRoundRect(
                cx - pillHalfWidth, cy - badgeRadius,
                cx + pillHalfWidth, cy + badgeRadius,
                badgeRadius, badgeRadius, badgePaint
            )
            val textBaseline = cy - (badgeTextPaint.ascent() + badgeTextPaint.descent()) / 2
            canvas.drawText(badgeText, cx, textBaseline, badgeTextPaint)
        }
    }

    /** Sends a bubble pulled out of the expanded row back to its slot. */
    private fun returnToRow() {
        springX.endValue = chatHeads.expandedRowX(chatHeads.heads.indexOf(this), width)
        springY.endValue = chatHeads.expandedRowY()
        if (isActive) {
            chatHeads.content.showContent()
        }
    }

    /**
     * Adds the hint and the actions TalkBack offers on this bubble to
     * [info]: expand, or collapse while expanded, and close.
     */
    fun describeActions(info: AccessibilityNodeInfoCompat) {
        val semantics = chatHeads.host.settings.semantics
        semantics.hint?.let { info.hintText = it }
        info.addAction(
            AccessibilityNodeInfoCompat.AccessibilityActionCompat(
                AccessibilityNodeInfoCompat.ACTION_CLICK,
                if (chatHeads.expanded) semantics.collapseAction else semantics.expandAction
            )
        )
        info.addAction(
            AccessibilityNodeInfoCompat.AccessibilityActionCompat(
                AccessibilityNodeInfoCompat.ACTION_DISMISS,
                semantics.closeAction
            )
        )
    }

    /**
     * Runs TalkBack's click or dismiss [action] on this bubble and
     * returns true, or returns false for any other action.
     */
    fun performBubbleAction(action: Int): Boolean {
        when (action) {
            AccessibilityNodeInfoCompat.ACTION_CLICK -> {
                if (chatHeads.expanded) selectOrCollapse() else chatHeads.performExpand()
                return true
            }
            AccessibilityNodeInfoCompat.ACTION_DISMISS -> {
                chatHeads.host.onAllChatHeadsClosed()
                return true
            }
        }
        return false
    }

    /**
     * In the expanded row, collapses the panel when this bubble is the
     * active one and shows this bubble's content otherwise. A tap and
     * TalkBack's click action both end here.
     */
    private fun selectOrCollapse() {
        if (isActive) {
            chatHeads.collapse()
            return
        }
        chatHeads.heads.find { it.isActive }?.isActive = false
        isActive = true
        chatHeads.changeContent()
    }

    override fun onTouch(v: View?, event: MotionEvent?): Boolean {
        val currentChatHead = chatHeads.heads.find { it == v }!!
        when (event!!.actionMasked) {
            MotionEvent.ACTION_DOWN -> {
                initialX = x
                initialY = y
                initialTouchX = event.rawX
                initialTouchY = event.rawY
                scaleX = 0.9f
                scaleY = 0.9f
            }
            MotionEvent.ACTION_UP -> {
                if (!moving) {
                    currentChatHead.selectOrCollapse()
                } else {
                    returnToRow()
                }
                scaleX = 1f
                scaleY = 1f
                moving = false
            }
            MotionEvent.ACTION_CANCEL -> {
                if (moving) returnToRow()
                scaleX = 1f
                scaleY = 1f
                moving = false
            }
            MotionEvent.ACTION_MOVE -> {
                if (distanceSquared(initialTouchX, event.rawX, initialTouchY, event.rawY) > CHAT_HEAD_DRAG_TOLERANCE * CHAT_HEAD_DRAG_TOLERANCE && !moving) {
                    moving = true
                    if (isActive) {
                        chatHeads.content.hideContent()
                    }
                }
                if (moving) {
                    springX.currentValue = initialX + (event.rawX - initialTouchX).toDouble()
                    springY.currentValue = initialY + (event.rawY - initialTouchY).toDouble()
                }
            }
        }
        return true
    }
}
