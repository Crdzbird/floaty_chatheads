package ni.devotion.floaty_chatheads

import android.content.Context
import android.graphics.Color
import android.view.Gravity
import android.view.View
import android.view.accessibility.AccessibilityEvent
import android.widget.FrameLayout
import io.flutter.embedding.android.FlutterTextureView
import io.flutter.embedding.android.FlutterView
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.renderer.FlutterUiDisplayListener
import ni.devotion.floaty_chatheads.floating_chathead.ChatHeadMetrics
import ni.devotion.floaty_chatheads.floating_chathead.SpringConfigs
import ni.devotion.floaty_chatheads.floating_chathead.spring.SimpleSpringListener
import ni.devotion.floaty_chatheads.floating_chathead.spring.Spring
import ni.devotion.floaty_chatheads.floating_chathead.spring.SpringSystem
import ni.devotion.floaty_chatheads.session.OverlaySemantics
import ni.devotion.floaty_chatheads.utils.FloatyLog

/**
 * Hosts the overlay's [FlutterView] and animates it open and closed.
 *
 * [showContent] grows the panel at once when the Flutter UI is already on
 * screen. Otherwise, for example right after a fresh engine started or
 * after the window surface was released, the panel is laid out invisibly
 * and grows as soon as Flutter displays its first frame, or after
 * [FIRST_FRAME_TIMEOUT_MS] at the latest. The engine is resumed when the
 * panel opens and paused once it has fully closed; platform messages keep
 * flowing while it is paused.
 */
internal class FlutterContentPanel(
    context: Context,
    private val semantics: () -> OverlaySemantics,
    springSystem: SpringSystem = SpringSystem.create(),
) : FrameLayout(context) {
    companion object {
        /** Longest wait for the first Flutter frame before the panel opens anyway. */
        private const val FIRST_FRAME_TIMEOUT_MS = 800L
        private const val HIDDEN_SCALE = 0.01
    }

    private val scaleSpring: Spring = springSystem.createSpring()
    private var flutterView: FlutterView? = null
    private var engine: FlutterEngine? = null
    private var engineActive = false
    private var showing = false
    private var firstFrameListener: FlutterUiDisplayListener? = null
    private val firstFrameTimeout = Runnable { reveal() }

    private var targetWidthPx: Int? = null
    private var targetHeightPx: Int? = null

    /** Called on the main thread each time the panel has fully closed. */
    var onHidden: (() -> Unit)? = null

    init {
        visibility = View.GONE
        scaleSpring.springConfig = SpringConfigs.CONTENT_SCALE
        scaleSpring.currentValue = 0.0
        scaleSpring.addListener(object : SimpleSpringListener() {
            override fun onSpringUpdate(spring: Spring) {
                val value = spring.currentValue.toFloat()
                scaleX = value
                scaleY = value
            }

            override fun onSpringAtRest(spring: Spring) {
                if (spring.currentValue < HIDDEN_SCALE) finishHide()
            }
        })

        contentDescription = semantics().panel
        importantForAccessibility = IMPORTANT_FOR_ACCESSIBILITY_YES
    }

    /**
     * Store and immediately apply target dimensions (in px).
     * The values are re-applied in [showContent] to guarantee they
     * survive the GONE to VISIBLE layout transition.
     */
    fun setContentSize(widthPx: Int, heightPx: Int) {
        FloatyLog.d { "setContentSize() widthPx=$widthPx, heightPx=$heightPx" }
        targetWidthPx = widthPx
        targetHeightPx = heightPx
        applyTargetSize()
    }

    private fun applyTargetSize() {
        val w = targetWidthPx ?: return
        val h = targetHeightPx ?: return
        layoutParams = LayoutParams(w, h).apply {
            gravity = Gravity.CENTER
        }
        FloatyLog.d { "applyTargetSize() w=$w, h=$h" }
    }

    override fun onMeasure(widthMeasureSpec: Int, heightMeasureSpec: Int) {
        val tw = targetWidthPx
        val th = targetHeightPx
        if (tw != null && tw > 0 && th != null && th > 0) {
            val wSpec = MeasureSpec.makeMeasureSpec(fit(tw, maxWidthPx), MeasureSpec.EXACTLY)
            val hSpec = MeasureSpec.makeMeasureSpec(fit(th, maxHeightPx), MeasureSpec.EXACTLY)
            FloatyLog.d {
                "onMeasure() FORCING tw=$tw, th=$th (incoming: " +
                    "${MeasureSpec.getSize(widthMeasureSpec)}x${MeasureSpec.getSize(heightMeasureSpec)})"
            }
            super.onMeasure(wSpec, hSpec)
        } else {
            super.onMeasure(widthMeasureSpec, heightMeasureSpec)
        }
    }

    private var maxWidthPx = 0
    private var maxHeightPx = 0

    /**
     * Caps the panel to an overlay of [width] by [height] px, leaving room
     * for the expanded bubble row, so a panel larger than the screen (for
     * example after a rotation) is shrunk instead of covering the row.
     */
    fun fitTo(width: Int, height: Int) {
        val row = ChatHeadMetrics.CHAT_HEAD_SIZE + 2 * ChatHeadMetrics.CHAT_HEAD_EXPANDED_MARGIN_TOP.toInt()
        val maxHeight = (height - row).coerceAtLeast(row)
        maxWidthPx = width
        maxHeightPx = maxHeight
    }

    /** [size] capped to [available] when it is known. */
    private fun fit(size: Int, available: Int): Int =
        if (available > 0) size.coerceAtMost(available) else size

    override fun onSizeChanged(w: Int, h: Int, oldw: Int, oldh: Int) {
        super.onSizeChanged(w, h, oldw, oldh)
        FloatyLog.d {
            "onSizeChanged() ${oldw}x$oldh -> ${w}x$h (target=${targetWidthPx}x$targetHeightPx)"
        }
    }

    fun attachEngine(engine: FlutterEngine) {
        FloatyLog.d { "attachEngine() called. visibility=$visibility, childCount=$childCount" }
        val textureView = FlutterTextureView(context)
        flutterView = FlutterView(context, textureView).apply {
            attachToFlutterEngine(engine)
            isFocusable = true
            isFocusableInTouchMode = true
            setBackgroundColor(Color.TRANSPARENT)
        }
        addView(
            flutterView,
            LayoutParams(LayoutParams.MATCH_PARENT, LayoutParams.MATCH_PARENT),
        )
        this.engine = engine
        engine.lifecycleChannel.appIsResumed()
        engineActive = true
        FloatyLog.d { "attachEngine() done. childCount=$childCount" }
    }

    fun detachEngine() {
        cancelFirstFrameWait()
        flutterView?.detachFromFlutterEngine()
        removeAllViews()
        flutterView = null
        engine = null
        engineActive = false
    }

    /** Destroys the scale spring and drops pending callbacks. */
    fun release() {
        cancelFirstFrameWait()
        onHidden = null
        scaleSpring.destroy()
    }

    fun showContent() {
        applyTargetSize()
        setEngineActive(true)
        FloatyLog.d {
            "showContent() lp.w=${layoutParams?.width}, lp.h=${layoutParams?.height}, " +
                "targetW=$targetWidthPx, targetH=$targetHeightPx"
        }
        showing = true
        visibility = View.VISIBLE
        forceLayout()
        requestLayout()
        val view = flutterView
        if (view == null || view.hasRenderedFirstFrame()) {
            reveal()
        } else {
            awaitFirstFrame(view)
        }
        post {
            FloatyLog.d {
                "showContent() POST-LAYOUT: measuredW=$measuredWidth, measuredH=$measuredHeight, " +
                    "w=$width, h=$height, lp.w=${layoutParams?.width}, lp.h=${layoutParams?.height}"
            }
            val tw = targetWidthPx
            val th = targetHeightPx
            if (tw != null && tw > 0 && th != null && th > 0) {
                if (measuredWidth != tw || measuredHeight != th) {
                    FloatyLog.w {
                        "DIMENSION MISMATCH! Forcing re-measure: target=${tw}x$th, " +
                            "actual=${measuredWidth}x$measuredHeight"
                    }
                    val wSpec = MeasureSpec.makeMeasureSpec(tw, MeasureSpec.EXACTLY)
                    val hSpec = MeasureSpec.makeMeasureSpec(th, MeasureSpec.EXACTLY)
                    measure(wSpec, hSpec)
                    layout(left, top, left + tw, top + th)
                }
            }
        }
    }

    fun hideContent() {
        showing = false
        cancelFirstFrameWait()
        scaleSpring.endValue = 0.0
        announceForAccessibility(semantics().panelHiddenAnnouncement)
        if (scaleSpring.isAtRest && scaleSpring.currentValue < HIDDEN_SCALE) finishHide()
    }

    private fun reveal() {
        cancelFirstFrameWait()
        if (!showing) return
        scaleSpring.endValue = 1.0
        sendAccessibilityEvent(AccessibilityEvent.TYPE_VIEW_FOCUSED)
    }

    private fun awaitFirstFrame(view: FlutterView) {
        if (firstFrameListener != null) return
        FloatyLog.d { "showContent() waiting for the first Flutter frame" }
        val listener = object : FlutterUiDisplayListener {
            override fun onFlutterUiDisplayed() {
                post { if (firstFrameListener === this) reveal() }
            }

            override fun onFlutterUiNoLongerDisplayed() {}
        }
        firstFrameListener = listener
        view.addOnFirstFrameRenderedListener(listener)
        postDelayed(firstFrameTimeout, FIRST_FRAME_TIMEOUT_MS)
    }

    private fun cancelFirstFrameWait() {
        removeCallbacks(firstFrameTimeout)
        val listener = firstFrameListener ?: return
        firstFrameListener = null
        flutterView?.removeOnFirstFrameRenderedListener(listener)
    }

    private fun finishHide() {
        if (showing) return
        visibility = View.GONE
        setEngineActive(false)
        onHidden?.invoke()
    }

    private fun setEngineActive(active: Boolean) {
        val target = engine ?: return
        if (engineActive == active) return
        engineActive = active
        if (active) {
            target.lifecycleChannel.appIsResumed()
        } else {
            target.lifecycleChannel.appIsPaused()
        }
    }
}
