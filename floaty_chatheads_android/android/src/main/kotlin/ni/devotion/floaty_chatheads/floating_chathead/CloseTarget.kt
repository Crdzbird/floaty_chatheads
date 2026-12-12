package ni.devotion.floaty_chatheads.floating_chathead

import android.annotation.SuppressLint
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.PixelFormat
import android.graphics.PorterDuff
import android.graphics.PorterDuffColorFilter
import android.graphics.Rect
import android.graphics.RectF
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.widget.FrameLayout
import android.widget.RelativeLayout
import androidx.core.content.ContextCompat
import ni.devotion.floaty_chatheads.floating_chathead.spring.SimpleSpringListener
import ni.devotion.floaty_chatheads.floating_chathead.spring.Spring
import ni.devotion.floaty_chatheads.R
import ni.devotion.floaty_chatheads.floating_chathead.ChatHeadMetrics.CLOSE_ADDITIONAL_SIZE
import ni.devotion.floaty_chatheads.floating_chathead.ChatHeadMetrics.CLOSE_SIZE

/**
 * The close target at the bottom of the overlay and its gradient. It
 * fades in while a bubble is dragged and pulls a captured bubble along.
 */
@SuppressLint("ViewConstructor")
internal class CloseTarget(private val chatHeads: ChatHeads) : View(chatHeads.context) {
    private var params = WindowManager.LayoutParams(
        CLOSE_SIZE + CLOSE_ADDITIONAL_SIZE,
        CLOSE_SIZE + CLOSE_ADDITIONAL_SIZE,
            WindowManagerHelper.getLayoutFlag(),
        WindowManager.LayoutParams.FLAG_HARDWARE_ACCELERATED or WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS or WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE,
        PixelFormat.TRANSLUCENT
    )

    private var gradientParams = FrameLayout.LayoutParams(RelativeLayout.LayoutParams.MATCH_PARENT, WindowManagerHelper.dpToPx(150f))
    var springY: Spring = chatHeads.springSystem.createSpring()
    var springX: Spring = chatHeads.springSystem.createSpring()
    var springAlpha: Spring = chatHeads.springSystem.createSpring()
    var springScale: Spring = chatHeads.springSystem.createSpring()
    val paint = Paint()
    private val closePaint = Paint()
    private val nativeSize = BitmapFactory.Options().apply { inScaled = false }
    val gradient = FrameLayout(context)

    /** Unscaled source bitmap for the close background (decoded once). */
    private val bgSourceBitmap: Bitmap = chatHeads.host.icons.closeBackground
        ?: BitmapFactory.decodeResource(context.resources, R.drawable.close_bg, nativeSize)

    /**
     * Source rect over [bgSourceBitmap]: the full bitmap, computed once.
     * Used with [bgDstRect] in [onDraw] so the close-bg scale animation
     * does not allocate a new bitmap per spring tick.
     */
    private val bgSrcRect = Rect(0, 0, bgSourceBitmap.width, bgSourceBitmap.height)

    /** Destination rect re-used across draws (mutated in [onDraw]). */
    private val bgDstRect = RectF()

    /** Current animated size in px (driven by [springScale]). */
    private var bgCurrentSize: Float = CLOSE_SIZE.toFloat()

    /** Paint dedicated to the scaled bg; a bilinear filter keeps the
     *  upscaled gradient smooth. Kept separate from [paint] so the
     *  close-icon rendering is unaffected. */
    private val bgPaint = Paint(Paint.FILTER_BITMAP_FLAG or Paint.ANTI_ALIAS_FLAG)

    private var bitmapClose: Bitmap? = null

    fun hide() {
        springY.endValue = hiddenY()
        springX.endValue = hiddenX()
        springAlpha.endValue = 0.0
    }

    /**
     * Moves a hidden target to its hidden spot for the current overlay
     * size, so a rotation does not leave it where the old size put it.
     */
    fun refit() {
        if (springAlpha.endValue != 0.0 || chatHeads.state.captured) return
        springX.currentValue = hiddenX()
        springY.currentValue = hiddenY()
    }

    private fun area(): ScreenSize =
        if (chatHeads.width > 0 && chatHeads.height > 0) {
            ScreenSize(chatHeads.width, chatHeads.height)
        } else {
            chatHeads.screenSize()
        }

    private fun hiddenX(): Double = area().widthPixels.toDouble() / 2 - width / 2

    private fun hiddenY(): Double = area().heightPixels.toDouble() + height

    /** True when the target is faded out and no longer animating. */
    val isSettledHidden: Boolean
        get() = springAlpha.isAtRest && springY.isAtRest && springAlpha.currentValue < 0.01

    /** Destroys every spring of the close target. */
    fun destroySprings() {
        springY.destroy()
        springX.destroy()
        springAlpha.destroy()
        springScale.destroy()
    }

    fun show() {
        visibility = View.VISIBLE
        springAlpha.endValue = 1.0
        announceForAccessibility(chatHeads.host.settings.semantics.closeTargetAnnouncement)
    }

    private fun onPositionUpdate() {
        if (chatHeads.state.captured) {
            chatHeads.topChatHead!!.springX.endValue = springX.currentValue + width / 2 - chatHeads.topChatHead!!.width / 2 + 2
            chatHeads.topChatHead!!.springY.endValue = springY.currentValue + height / 2 - chatHeads.topChatHead!!.height / 2 + 2
        }
    }

    init {
        val closeIconSize = if (chatHeads.host.icons.closeIsWidget) {
            CLOSE_SIZE
        } else {
            WindowManagerHelper.dpToPx(28f)
        }
        val closeSource = chatHeads.host.icons.close
        bitmapClose = if (closeSource != null) {
            Bitmap.createScaledBitmap(closeSource, closeIconSize, closeIconSize, false)
        } else {
            Bitmap.createScaledBitmap(BitmapFactory.decodeResource(context.resources, R.drawable.close, nativeSize), WindowManagerHelper.dpToPx(28f), WindowManagerHelper.dpToPx(28f), false)
        }

        chatHeads.host.settings.theme.closeTintColor?.let { tint ->
            closePaint.colorFilter = PorterDuffColorFilter(tint, PorterDuff.Mode.SRC_IN)
        }

        this.setLayerType(View.LAYER_TYPE_HARDWARE, paint)
        visibility = View.INVISIBLE
        hide()
        springY.addListener(object : SimpleSpringListener() {
            override fun onSpringUpdate(spring: Spring) {
                y = spring.currentValue.toFloat()
                if (chatHeads.state.captured && chatHeads.state.wasMoving) {
                    chatHeads.topChatHead!!.springY.currentValue = spring.currentValue
                }
                onPositionUpdate()
            }

            override fun onSpringAtRest(spring: Spring) {
                chatHeads.idle.sleepIfIdle()
            }
        })
        springX.addListener(object : SimpleSpringListener() {
            override fun onSpringUpdate(spring: Spring) {
                x = spring.currentValue.toFloat()
                onPositionUpdate()
            }
        })
        springScale.addListener(object : SimpleSpringListener() {
            override fun onSpringUpdate(spring: Spring) {
                bgCurrentSize = (spring.currentValue + CLOSE_SIZE).toFloat()
                invalidate()
            }
        })
        springAlpha.addListener(object : SimpleSpringListener() {
            override fun onSpringUpdate(spring: Spring) {
                gradient.alpha = spring.currentValue.toFloat()
            }

            override fun onSpringAtRest(spring: Spring) {
                chatHeads.idle.sleepIfIdle()
            }
        })
        springScale.springConfig = SpringConfigs.CLOSE_SCALE
        springY.springConfig = SpringConfigs.CLOSE_Y
        params.gravity = Gravity.START or Gravity.TOP
        gradientParams.gravity = Gravity.BOTTOM
        gradient.background = ContextCompat.getDrawable(context, R.drawable.gradient_bg)
        springAlpha.currentValue = 0.0
        z = 100f

        contentDescription = chatHeads.host.settings.semantics.closeTarget
        importantForAccessibility = IMPORTANT_FOR_ACCESSIBILITY_YES
        accessibilityLiveRegion = ACCESSIBILITY_LIVE_REGION_POLITE

        chatHeads.addView(this, params)
        chatHeads.addView(gradient, gradientParams)
    }

    override fun onDraw(canvas: Canvas) {
        val cx = width / 2f
        val cy = height / 2f
        val half = bgCurrentSize / 2f
        bgDstRect.set(cx - half, cy - half, cx + half, cy + half)
        canvas.drawBitmap(bgSourceBitmap, bgSrcRect, bgDstRect, bgPaint)

        bitmapClose?.let {
            val drawPaint = if (chatHeads.host.settings.theme.closeTintColor != null) closePaint else paint
            canvas.drawBitmap(it, cx - it.width.toFloat() / 2, cy - it.height.toFloat() / 2, drawPaint)
        }
    }
}
