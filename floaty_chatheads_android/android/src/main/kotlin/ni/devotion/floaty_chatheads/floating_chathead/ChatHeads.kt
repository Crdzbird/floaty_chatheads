package ni.devotion.floaty_chatheads.floating_chathead

import android.annotation.SuppressLint
import android.content.Context
import android.graphics.PixelFormat
import android.os.Handler
import android.os.Looper
import android.view.*
import android.widget.FrameLayout
import android.view.VelocityTracker
import android.view.accessibility.AccessibilityManager
import ni.devotion.floaty_chatheads.floating_chathead.spring.SimpleSpringListener
import ni.devotion.floaty_chatheads.floating_chathead.spring.Spring
import ni.devotion.floaty_chatheads.floating_chathead.spring.SpringChain
import ni.devotion.floaty_chatheads.floating_chathead.spring.SpringSystem
import ni.devotion.floaty_chatheads.floating_chathead.spring.SpringSystemListener
import java.util.*
import kotlin.math.*
import ni.devotion.floaty_chatheads.FlutterContentPanel
import ni.devotion.floaty_chatheads.services.FloatyContentJobService
import ni.devotion.floaty_chatheads.utils.EntranceAnimation
import ni.devotion.floaty_chatheads.utils.OverlayConfig
import ni.devotion.floaty_chatheads.utils.PanelAnchor


/**
 * Full-screen overlay window holding the bubbles' views, the content
 * panel and the close target. The collapsed bubbles are drawn by the
 * separate [BubbleWindow].
 *
 * While collapsed and idle this window's root is set to GONE, so it has
 * no surface, costs nothing to compose and cannot obscure touches. It is
 * shown again when a drag passes the touch slop, on expand and when a
 * bubble is added.
 */
class ChatHeads(context: Context) : View.OnTouchListener, FrameLayout(context) {
    companion object {
        val CHAT_HEAD_OUT_OF_SCREEN_X: Int = WindowManagerHelper.dpToPx(10f)
        val CHAT_HEAD_SIZE: Int = WindowManagerHelper.dpToPx(64f)
        val CHAT_HEAD_PADDING: Int = WindowManagerHelper.dpToPx(6f)
        val CHAT_HEAD_EXPANDED_PADDING: Int = WindowManagerHelper.dpToPx(4f)
        val CHAT_HEAD_EXPANDED_MARGIN_TOP: Float = WindowManagerHelper.dpToPx(4f).toFloat()
        val CLOSE_SIZE = WindowManagerHelper.dpToPx(64f)
        val CLOSE_CAPTURE_DISTANCE = WindowManagerHelper.dpToPx(100f)
        val CLOSE_ADDITIONAL_SIZE = WindowManagerHelper.dpToPx(24f)
        const val CHAT_HEAD_DRAG_TOLERANCE: Float = 20f
        private const val CLOSE_DELAY_MS = 200L
        private const val HIDE_DELAY_MS = 300L
        private const val MOVING_OUT_OF_CLOSE_MS = 100L

        /** Delay before an idle check after a change that fires no spring rest. */
        private const val SLEEP_CHECK_DELAY_MS = 300L

        /** Units passed to [VelocityTracker.computeCurrentVelocity]: px per second. */
        private const val VELOCITY_UNITS_PX_PER_SECOND = 1000
        /** Factor from px per second to the velocity scale the springs were tuned with. */
        private const val SPRING_VELOCITY_SCALE = 2.0
        /** Scaled horizontal velocity beyond which a release is a fling. */
        private const val FLING_VELOCITY_THRESHOLD = 3500.0
        /** Scaled vertical velocity above which the bubble keeps its Y momentum on snap. */
        private const val DIRECTIONAL_SNAP_VELOCITY = 20.0
        /** Hard clamp applied to Y velocity when the bubble leaves the screen. */
        private const val EDGE_Y_VELOCITY_CLAMP = 3000.0
        /** Soft clamp applied to Y velocity near the vertical bounds. */
        private const val SOFT_Y_VELOCITY_CLAMP = 500.0
        fun distance(x1: Float, x2: Float, y1: Float, y2: Float): Float {
            return ((x1 - x2).pow(2) + (y1-y2).pow(2))
        }
    }
    /** Spring system shared by every bubble, the close target and the panel. */
    internal val springSystem: SpringSystem = SpringSystem.create()

    /** Runs this window's delayed work; cleared in [cleanup]. */
    private val uiHandler = Handler(Looper.getMainLooper())

    /** Pops the overlay's routes, then collapses, on Back while expanded. */
    private val backHandler = OverlayBackHandler(this) { if (toggled) collapse() }
    private val sleepCheck = Runnable { sleepIfIdle() }

    /** True while the root is GONE because the overlay is collapsed and idle. */
    private var asleep = false

    /** True when the bubble position changed and is saved once its springs rest. */
    private var positionDirty = false

    var wasMoving = false
    var captured = false
    var movingOutOfClose = false
    private var initialX = 0.0f
    private var initialY = 0.0f
    private var initialTouchX = 0.0f
    private var initialTouchY = 0.0f
    private var initialVelocityX = 0.0
    private var initialVelocityY = 0.0
    private var lastY = 0.0
    private var moving = false
    var toggled = false
        private set
    private var collapsing = false
    private var blockAnim = false
    private var horizontalSpringChain: SpringChain? = null
    private var verticalSpringChain: SpringChain? = null
    /** True when the collapsed bubble is snapped to the right edge. */
    internal var isOnRight = false
        private set

    /** Anchor resolved once per expand; never re-evaluated per spring tick,
     *  so an AUTO anchor cannot flip-flop mid-animation. */
    private var effectiveAnchor = PanelAnchor.BELOW
    private var velocityTracker: VelocityTracker? = null
    private val windowOrigin = IntArray(2)
    private val bubbleWindow = BubbleWindow(this)
    var topChatHead: ChatHead? = null
    var content = FlutterContentPanel(context, springSystem)
    private var close = Close(this)
    var chatHeads = ArrayList<ChatHead>()

    private val positionStore = ChatHeadPositionStore(context)

    private var params = WindowManager.LayoutParams(
        WindowManager.LayoutParams.MATCH_PARENT,
        WindowManager.LayoutParams.MATCH_PARENT,
            WindowManagerHelper.getLayoutFlag(),
        WindowManager.LayoutParams.FLAG_HARDWARE_ACCELERATED or WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS or WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE,
        PixelFormat.TRANSLUCENT
    )

    private var debugOverlayView: DebugOverlayView? = null

    /** Pushes the bubble window move once per frame, after the springs advanced. */
    private val frameListener = object : SpringSystemListener {
        override fun onBeforeIntegrate(springSystem: SpringSystem) {}

        override fun onAfterIntegrate(springSystem: SpringSystem) {
            bubbleWindow.flush()
        }
    }

    init {
        context.setTheme(android.R.style.Theme_DeviceDefault_Light_NoActionBar)
        params.gravity = Gravity.START or Gravity.TOP
        params.dimAmount = 0.7f
        FloatyContentJobService.instance?.windowManager?.addView(bubbleWindow, bubbleWindow.params)
        FloatyContentJobService.instance?.windowManager?.addView(this, params)
        this.addView(content)
        content.onHidden = { sleepIfIdle() }
        springSystem.addListener(frameListener)

        if (OverlayConfig.debugMode) {
            debugOverlayView = DebugOverlayView(this)
        }

        bubbleWindow.setOnTouchListener(this)
        this.setOnTouchListener{ v, event ->
            v.performClick()
            when (event.action) {
                MotionEvent.ACTION_UP -> {
                    if (v == this) {
                        collapse()
                    }
                }

            }
            return@setOnTouchListener false
        }
    }

    /**
     * Re-places the bubbles after a rotation or window resize. The root
     * is shown so it is laid out at the new size, and [onSizeChanged]
     * then moves the bubbles.
     */
    fun onScreenChanged() {
        if (topChatHead == null) return
        wake()
        requestLayout()
        scheduleSleepCheck()
    }

    override fun dispatchKeyEvent(event: KeyEvent): Boolean {
        if (toggled && backHandler.onKey(event)) return true
        return super.dispatchKeyEvent(event)
    }

    override fun onMeasure(widthMeasureSpec: Int, heightMeasureSpec: Int) {
        content.fitTo(MeasureSpec.getSize(widthMeasureSpec), MeasureSpec.getSize(heightMeasureSpec))
        super.onMeasure(widthMeasureSpec, heightMeasureSpec)
    }

    override fun onSizeChanged(w: Int, h: Int, oldw: Int, oldh: Int) {
        super.onSizeChanged(w, h, oldw, oldh)
        if (oldw <= 0 || oldh <= 0) return
        post(::reflow)
    }

    /**
     * Fits the bubbles to the current view size: a collapsed bubble goes
     * back to its side inside the view, an expanded row and panel are laid
     * out again.
     */
    private fun reflow() {
        val top = topChatHead ?: return
        if (toggled) return relayoutExpanded(top)
        if (moving || width <= 0 || height <= 0) return
        val target = ChatHeadSnapResolver.reflow(
            top.springX.currentValue,
            top.springY.currentValue,
            top.width,
            top.height,
            ScreenSize(width, height),
            ChatHeadSnapResolver.snapOffsetPx(),
            OverlayConfig.snapEdge,
            isOnRight,
        )
        isOnRight = target.onRight
        initialY = target.y.toFloat()
        top.springX.currentValue = target.x
        top.springY.currentValue = target.y
        positionDirty = true
        onBubbleChanged(contentChanged = false)
        onHeadAtRest(top)
    }

    /** Moves the expanded row and the panel to fit the current overlay size. */
    private fun relayoutExpanded(top: ChatHead) {
        if (!toggled) return
        effectiveAnchor = resolveAnchor()
        val rowY = expandedRowY()
        chatHeads.forEachIndexed { index, it ->
            it.springY.endValue = rowY
            it.springX.endValue = expandedRowX(index, it.width)
        }
        positionPanel(top, atTarget = true)
    }

    fun setTop(chatHead: ChatHead) {
        topChatHead?.isTop = false
        chatHead.isTop = true
        topChatHead = chatHead
    }

    fun fixPositions(animation: Boolean = true) {
        if (topChatHead == null) return
        val offset = ChatHeadSnapResolver.snapOffsetPx()
        val metrics = WindowManagerHelper.getScreenSize()
        val newX = if (isOnRight) {
            metrics.widthPixels - topChatHead!!.width + offset.toDouble()
        } else {
            -offset.toDouble()
        }
        val newY = initialY.toDouble()
        if (animation) {
            topChatHead!!.springX.endValue = newX
            topChatHead!!.springY.endValue = newY
        } else {
            topChatHead!!.springX.currentValue = newX
            topChatHead!!.springY.currentValue = newY
        }
        positionDirty = true
        topChatHead?.let(::onHeadAtRest)
    }

    private fun destroySpringChains() {
        horizontalSpringChain?.let {
            for (spring in it.allSprings) {
                spring.destroy()
            }
        }
        verticalSpringChain?.let {
            for (spring in it.allSprings) {
                spring.destroy()
            }
        }
        verticalSpringChain = null
        horizontalSpringChain = null
    }

    @SuppressLint("NewApi")
    private fun resetSpringChains() {
       destroySpringChains()
        horizontalSpringChain = SpringChain.create(0, 0, 200, 15)
        verticalSpringChain = SpringChain.create(0, 0, 200, 15)
        chatHeads.forEachIndexed { index, element ->
            element.z = index.toFloat()
            if (element.isTop) {
                horizontalSpringChain!!.addSpring(object : SimpleSpringListener() { })
                verticalSpringChain!!.addSpring(object : SimpleSpringListener() { })

                element.z = chatHeads.size.toFloat()
                horizontalSpringChain!!.setControlSpringIndex(index)
                verticalSpringChain!!.setControlSpringIndex(index)
            } else {
                horizontalSpringChain!!.addSpring(object : SimpleSpringListener() {
                    override fun onSpringUpdate(spring: Spring) {
                        if (!toggled && !blockAnim) {
                            if (collapsing) {
                                element.springX.endValue = spring.endValue + (chatHeads.size - 1 - index) * CHAT_HEAD_PADDING * if (isOnRight) 1 else -1
                            } else {
                                element.springX.currentValue = spring.currentValue + (chatHeads.size - 1 - index) * CHAT_HEAD_PADDING * if (isOnRight) 1 else -1
                            }
                        }
                    }
                })
                verticalSpringChain!!.addSpring(object : SimpleSpringListener() {
                    override fun onSpringUpdate(spring: Spring) {
                        if (!toggled && !blockAnim) {
                            element.springY.currentValue = spring.currentValue
                        }
                    }
                })
            }
        }
    }

    fun add(id: String = "default", icon: android.graphics.Bitmap? = null): ChatHead {
        OverlayConfig.logD { "add() id=$id, entranceAnim=${OverlayConfig.entranceAnimation}, childCount=$childCount" }
        wake()
        chatHeads.forEach {
            it.visibility = View.VISIBLE
        }
        val chatHead = ChatHead(this, id = id, iconBitmap = icon)
        chatHeads.add(chatHead)

        var lx: Double
        var ly: Double
        val saved = positionStore.load()
        if (saved != null && topChatHead == null) {
            lx = saved.x.toDouble()
            ly = saved.y.toDouble()
            isOnRight = saved.onRight
            initialY = saved.y
        } else if (topChatHead != null) {
            lx = topChatHead!!.springX.currentValue
            ly = topChatHead!!.springY.currentValue
        } else {
            lx = -ChatHeadSnapResolver.snapOffsetPx().toDouble()
            ly = 0.0
        }

        setTop(chatHead)
        destroySpringChains()
        resetSpringChains()

        blockAnim = true

        chatHeads.forEachIndexed { index, element ->
            element.springX.currentValue = lx + (chatHeads.size - 1 - index) * CHAT_HEAD_PADDING * if (isOnRight) 1 else -1
            element.springY.currentValue = ly
        }

        when (OverlayConfig.entranceAnimation) {
            EntranceAnimation.POP -> {
                chatHead.scaleX = 0f
                chatHead.scaleY = 0f
                chatHead.animate()
                    .scaleX(1f).scaleY(1f)
                    .setDuration(350)
                    .setInterpolator(android.view.animation.OvershootInterpolator(1.2f))
                    .start()
            }
            EntranceAnimation.SLIDE_FROM_EDGE -> {
                val metrics = WindowManagerHelper.getScreenSize()
                val startX = if (isOnRight) metrics.widthPixels.toDouble() + chatHead.width
                             else -(chatHead.width.toDouble() * 2)
                chatHead.springX.currentValue = startX
                chatHead.springX.springConfig = SpringConfigs.NOT_DRAGGING
                chatHead.springX.endValue = lx
            }
            EntranceAnimation.FADE -> {
                chatHead.alpha = 0f
                chatHead.animate()
                    .alpha(1f)
                    .setDuration(400)
                    .start()
            }
            EntranceAnimation.NONE -> { /* no-op */ }
        }

        bubbleWindow.params.flags = bubbleWindow.params.flags and WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE.inv()
        bubbleWindow.apply()
        onBubbleChanged()
        scheduleSleepCheck()

        return chatHead
    }

    fun collapse() {
        toggled = false
        collapsing = true

        fixPositions()

        val activeId = chatHeads.find { it.isActive }?.id ?: topChatHead?.id ?: "default"

        chatHeads.forEach {
            it.isActive = false
        }
        content.hideContent()
        backHandler.unregister()
        setExpandedTouchRouting(expanded = false)
        redrawBubbles()

        announceForAccessibility("Chat collapsed")
        topChatHead?.requestFocus()

        FloatyContentJobService.instance?.notifyChatHeadCollapsed(activeId)
    }

    fun changeContent() {
        val chatHead = chatHeads.find { it.isActive } ?: return
        FloatyContentJobService.instance?.notifyChatHeadTapped(chatHead.id)
    }

    fun remove(id: String) {
        val chatHead = chatHeads.find { it.id == id } ?: return
        val wasActive = chatHead.isActive
        val wasTop = chatHead.isTop

        chatHeads.remove(chatHead)
        removeView(chatHead)
        chatHead.destroySprings()

        if (chatHeads.isEmpty()) {
            FloatyContentJobService.instance?.closeWindow(true)
            return
        }

        if (wasTop || wasActive) {
            val newTop = chatHeads.last()
            setTop(newTop)
            if (wasActive) {
                newTop.isActive = true
                changeContent()
            }
        }

        destroySpringChains()
        resetSpringChains()
        fixPositions()
        onBubbleChanged()
        scheduleSleepCheck()
    }

    /**
     * Keeps [bubbleWindow] on the collapsed stack. Called whenever a bubble
     * moves, scales, fades or redraws; [contentChanged] is false for pure
     * moves, which do not need a redraw.
     */
    fun onBubbleChanged(contentChanged: Boolean = true) {
        if (toggled) return
        val top = topChatHead ?: return
        bubbleWindow.follow(top, chatHeads.size, isOnRight, contentChanged)
    }

    /**
     * Called when a spring of [head] comes to rest. Once the top bubble
     * rests while collapsed this clears a stale collapse, saves a changed
     * position and lets the window sleep.
     */
    internal fun onHeadAtRest(head: ChatHead) {
        val top = topChatHead ?: return
        if (head !== top || toggled) return
        if (!top.springX.isAtRest || !top.springY.isAtRest) return
        collapsing = false
        if (positionDirty && !moving && !captured) {
            positionDirty = false
            positionStore.save(top.springX.currentValue, top.springY.currentValue, isOnRight)
        }
        sleepIfIdle()
    }

    /** Shows the root again after [sleepIfIdle] hid it. */
    private fun wake() {
        uiHandler.removeCallbacks(sleepCheck)
        if (!asleep) return
        asleep = false
        visibility = View.VISIBLE
    }

    /** Hides the root while the overlay is collapsed and nothing in it moves. */
    internal fun sleepIfIdle() {
        if (asleep || !isIdle()) return
        asleep = true
        visibility = View.GONE
    }

    private fun isIdle(): Boolean {
        val top = topChatHead ?: return false
        if (toggled || moving || captured) return false
        if (content.visibility != View.GONE || !close.isSettledHidden) return false
        if (!top.springX.isAtRest || !top.springY.isAtRest) return false
        if (OverlayConfig.debugMode) return false
        val accessibility = context.getSystemService(AccessibilityManager::class.java)
        return accessibility?.isTouchExplorationEnabled != true
    }

    private fun scheduleSleepCheck() {
        uiHandler.removeCallbacks(sleepCheck)
        uiHandler.postDelayed(sleepCheck, SLEEP_CHECK_DELAY_MS)
    }

    /** Moves bubble drawing between [bubbleWindow] and this window after a
     *  collapse or expand. */
    private fun redrawBubbles() {
        chatHeads.forEach { it.invalidate() }
        bubbleWindow.invalidate()
    }

    /**
     * Cancels pending callbacks, destroys every spring and removes the
     * bubble window that lives outside this view.
     */
    fun cleanup() {
        uiHandler.removeCallbacksAndMessages(null)
        backHandler.unregister()
        debugOverlayView?.stop()
        debugOverlayView = null
        destroySpringChains()
        chatHeads.forEach { it.destroySprings() }
        close.destroySprings()
        content.release()
        springSystem.removeAllListeners()
        bubbleWindow.release()
        try {
            FloatyContentJobService.instance?.windowManager?.removeView(bubbleWindow)
        } catch (_: Exception) {
        }
    }

    fun hideChatHeads(isClosed: Boolean = false) {
        close.hide()
        uiHandler.postDelayed({
            topChatHead?.let {
                it.springY.currentValue = 0.0
                it.springX.currentValue = 0.0
            }
            if (isClosed) {
                FloatyContentJobService.instance?.closeWindow(true)
            }
        }, HIDE_DELAY_MS)
    }

    /** Programmatically expand the chathead and show the content panel. */
    fun expand() {
        OverlayConfig.logD { "expand() called. toggled=$toggled, topChatHead=${topChatHead?.id}" }
        if (toggled || topChatHead == null) return
        performExpand()
    }

    /**
     * Shared expand body used by [expand] and the tap handler: snaps the
     * bubbles into the anchored row, makes the overlay touchable, and
     * starts the content reveal together with the expand springs. Callers
     * must ensure `!toggled` and a non-null [topChatHead].
     */
    private fun performExpand() {
        wake()
        toggled = true
        collapsing = false
        effectiveAnchor = resolveAnchor()
        val rowY = expandedRowY()
        chatHeads.forEachIndexed { index, it ->
            it.springX.springConfig = SpringConfigs.NOT_DRAGGING
            it.springY.springConfig = SpringConfigs.NOT_DRAGGING
            it.springY.endValue = rowY
            it.springX.endValue = expandedRowX(index, it.width)
        }
        setExpandedTouchRouting(expanded = true)
        backHandler.register()
        redrawBubbles()
        val top = topChatHead!!
        top.isActive = true
        changeContent()
        OverlayConfig.logD { "EXPAND: anchor=$effectiveAnchor, rowY=$rowY, showing content" }
        content.showContent()
        positionPanel(top)
        announceForAccessibility("Chat expanded")
        FloatyContentJobService.instance?.notifyChatHeadExpanded(top.id)
    }

    /** X position of the bubble at [index] in the expanded row (right-aligned). */
    internal fun expandedRowX(index: Int, bubbleWidth: Int): Double =
        overlayWidthPx() - bubbleWidth.toDouble() -
            (chatHeads.size - 1 - index) * (bubbleWidth + CHAT_HEAD_EXPANDED_PADDING).toDouble()

    /** Y position of the expanded bubble row for the resolved anchor. */
    internal fun expandedRowY(): Double = when (effectiveAnchor) {
        PanelAnchor.ABOVE ->
            overlayHeightPx() - CHAT_HEAD_SIZE -
                WindowManagerHelper.dpToPx(25f).toDouble()
        else -> CHAT_HEAD_EXPANDED_MARGIN_TOP.toDouble()
    }

    /** Resolves [OverlayConfig.panelAnchor]; AUTO picks BELOW when the panel
     *  fits under the top bubble row, otherwise ABOVE. */
    private fun resolveAnchor(): PanelAnchor = when (OverlayConfig.panelAnchor) {
        PanelAnchor.AUTO -> {
            val rowBottom = CHAT_HEAD_EXPANDED_MARGIN_TOP + CHAT_HEAD_SIZE
            if (rowBottom + CHAT_HEAD_EXPANDED_MARGIN_TOP + contentHeightPx() <= overlayHeightPx()) {
                PanelAnchor.BELOW
            } else {
                PanelAnchor.ABOVE
            }
        }
        else -> OverlayConfig.panelAnchor
    }

    /**
     * Routes touch input for the expanded/collapsed state: expanded sends
     * touches to the overlay (dimmed, focusable) and mutes the bubble
     * window; collapsed does the reverse.
     */
    private fun setExpandedTouchRouting(expanded: Boolean) {
        val wm = FloatyContentJobService.instance?.windowManager ?: return
        val bubbleParams = bubbleWindow.params
        bubbleParams.flags = if (expanded) {
            bubbleParams.flags or WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE
        } else {
            bubbleParams.flags and WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE.inv()
        }
        bubbleWindow.apply()
        params.flags = if (expanded) {
            (params.flags and WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE.inv()) or WindowManager.LayoutParams.FLAG_DIM_BEHIND or WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL and WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE.inv()
        } else {
            ((params.flags or WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE) and WindowManager.LayoutParams.FLAG_DIM_BEHIND.inv()) and WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL.inv() or WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE
        }
        wm.updateViewLayout(this, params)
    }

    /** Usable overlay width in px: the view's own laid-out width (child
     *  coordinates live in view space), raw metrics before first layout. */
    private fun overlayWidthPx(): Int =
        if (width > 0) width else WindowManagerHelper.getScreenSize().widthPixels

    /** Usable overlay height in px. The overlay window is offset from the
     *  physical screen top (status bar), so raw display metrics overshoot
     *  the bottom by that offset; the view's own height is the truth. */
    private fun overlayHeightPx(): Int =
        if (height > 0) height else WindowManagerHelper.getScreenSize().heightPixels

    /** Panel height in px: measured when laid out, otherwise the configured
     *  dp height, otherwise the full screen height. */
    private fun contentHeightPx(): Int {
        if (content.height > 0) return content.height
        val configured = OverlayConfig.contentHeight
        return if (configured != null && configured > 0) {
            WindowManagerHelper.dpToPx(configured.toFloat())
        } else {
            WindowManagerHelper.getScreenSize().heightPixels
        }
    }

    /** Panel width in px: measured when laid out, otherwise the configured
     *  dp width, otherwise the full screen width. */
    private fun contentWidthPx(): Int {
        if (content.width > 0) return content.width
        val configured = OverlayConfig.contentWidth
        return if (configured != null && configured > 0) {
            WindowManagerHelper.dpToPx(configured.toFloat())
        } else {
            WindowManagerHelper.getScreenSize().widthPixels
        }
    }

    /** Replace the icon bitmap of a specific chathead. */
    fun updateChatHeadIcon(id: String, bitmap: android.graphics.Bitmap) {
        val target = chatHeads.find { it.id == id } ?: topChatHead
        target?.updateIcon(bitmap)
    }

    /** Update the badge count on the top chathead (or a specific chathead by id). */
    fun updateBadge(count: Int, id: String? = null) {
        val target = if (id != null) chatHeads.find { it.id == id } else topChatHead
        target?.badgeCount = count
    }

    fun onSpringUpdate(chatHead: ChatHead, spring: Spring, totalVelocity: Int) {
        val metrics = WindowManagerHelper.getScreenSize()
        val top = topChatHead ?: return
        if (chatHead == top) {
            if (spring == chatHead.springX) {
                horizontalSpringChain?.controlSpring?.let { it.currentValue = spring.currentValue }
            }
            if (spring == chatHead.springY) {
                verticalSpringChain?.controlSpring?.let { it.currentValue = spring.currentValue }
            }
        }
        val drivesPanel = if (collapsing) chatHead === top else chatHead.isActive
        if (drivesPanel && content.visibility != View.GONE) {
            positionPanel(chatHead)
            if (toggled && totalVelocity % 100 == 0) {
                OverlayConfig.logD {
                    "onSpringUpdate: content.x=${content.x}, content.y=${content.y}, " +
                        "anchor=$effectiveAnchor, content.visibility=${content.visibility}, " +
                        "content.scale=${content.scaleX}, content.w=${content.width}, content.h=${content.height}"
                }
            }
        }
        if (!moving && distance(close.x, top.springX.currentValue.toFloat(), close.y, top.springY.currentValue.toFloat()) < CLOSE_CAPTURE_DISTANCE * CLOSE_CAPTURE_DISTANCE && !captured && close.visibility == View.VISIBLE) {
            top.springX.springConfig = SpringConfigs.CAPTURING
            top.springY.springConfig = SpringConfigs.CAPTURING
            top.springX.endValue = close.springX.endValue
            top.springY.endValue = close.springY.endValue
            uiHandler.postDelayed({
                hideChatHeads(false)
            }, HIDE_DELAY_MS)
            captured = true
        }
        if (wasMoving) {
            lastY = chatHead.springY.currentValue
            if (abs(chatHead.springY.velocity) > EDGE_Y_VELOCITY_CLAMP && (chatHead.springX.currentValue > metrics.widthPixels - chatHead.width + CHAT_HEAD_OUT_OF_SCREEN_X / 2 || chatHead.springX.currentValue < -CHAT_HEAD_OUT_OF_SCREEN_X / 2) && abs(initialVelocityX) > EDGE_Y_VELOCITY_CLAMP) {
                chatHead.springY.velocity = EDGE_Y_VELOCITY_CLAMP * if (initialVelocityY < 0) -1 else 1
            }
            if ((chatHead.springX.currentValue < -CHAT_HEAD_OUT_OF_SCREEN_X / 2 && initialVelocityX < -EDGE_Y_VELOCITY_CLAMP || chatHead.springX.currentValue > metrics.widthPixels - chatHead.width  + CHAT_HEAD_OUT_OF_SCREEN_X / 2) && abs(initialVelocityY) < abs(initialVelocityX)) {
                chatHead.springY.velocity = 0.0
            }
            if (abs(chatHead.springY.velocity) > SOFT_Y_VELOCITY_CLAMP) {
                if (chatHead.springY.currentValue < 0) {
                    chatHead.springY.velocity = -SOFT_Y_VELOCITY_CLAMP
                } else if (chatHead.springY.currentValue > overlayHeightPx()) {
                    chatHead.springY.velocity = SOFT_Y_VELOCITY_CLAMP
                }
            }

            if (!moving) {
                if (spring === chatHead.springX) {
                    val xPosition = chatHead.springX.currentValue
                    if (xPosition + chatHead.width > metrics.widthPixels && chatHead.springX.velocity > 0) {
                        val (snapX, snapRight) = ChatHeadSnapResolver.resolve(xPosition, chatHead.width)
                        chatHead.springX.springConfig = SpringConfigs.NOT_DRAGGING
                        chatHead.springX.endValue = snapX
                        isOnRight = snapRight
                        positionDirty = true
                    } else if (xPosition < 0 && chatHead.springX.velocity < 0) {
                        val (snapX, snapRight) = ChatHeadSnapResolver.resolve(xPosition, chatHead.width)
                        chatHead.springX.springConfig = SpringConfigs.NOT_DRAGGING
                        chatHead.springX.endValue = snapX
                        isOnRight = snapRight
                        positionDirty = true
                    }
                } else if (spring === chatHead.springY) {
                    val yPosition = chatHead.springY.currentValue
                    val bottom = overlayHeightPx()
                    if (yPosition + chatHead.height > bottom && chatHead.springY.velocity > 0) {
                        chatHead.springY.springConfig = SpringConfigs.NOT_DRAGGING
                        chatHead.springY.endValue = bottom - chatHead.height.toDouble() -
                                WindowManagerHelper.dpToPx(25f)
                    } else if (yPosition < 0 && chatHead.springY.velocity < 0) {
                        chatHead.springY.springConfig = SpringConfigs.NOT_DRAGGING
                        chatHead.springY.endValue = 0.0
                    }
                }
            }
        }
    }

    /**
     * Places the panel next to [anchor] for the resolved panel anchor, at
     * the bubble's current position or, with [atTarget], where its springs
     * are heading.
     */
    private fun positionPanel(anchor: ChatHead, atTarget: Boolean = false) {
        val panelWidth = contentWidthPx()
        val panelHeight = contentHeightPx()
        val x = if (atTarget) anchor.springX.endValue else anchor.springX.currentValue
        val y = if (atTarget) anchor.springY.endValue else anchor.springY.currentValue
        val bubbleX = x.toFloat()
        val bubbleY = y.toFloat()
        val rawX = bubbleX + anchor.width - panelWidth
        val maxX = (overlayWidthPx() - panelWidth).toFloat().coerceAtLeast(0f)
        val rawY = when (effectiveAnchor) {
            PanelAnchor.ABOVE ->
                bubbleY - CHAT_HEAD_EXPANDED_MARGIN_TOP - panelHeight
            else ->
                bubbleY + anchor.height + CHAT_HEAD_EXPANDED_MARGIN_TOP
        }
        val maxY = (overlayHeightPx() - panelHeight).toFloat().coerceAtLeast(0f)
        content.x = rawX.coerceIn(0f, maxX)
        content.y = rawY.coerceIn(0f, maxY)
        content.pivotX = (bubbleX + anchor.width / 2f - content.x)
            .coerceIn(0f, panelWidth.toFloat())
        content.pivotY = if (effectiveAnchor == PanelAnchor.ABOVE) panelHeight.toFloat() else 0f
    }

    /** Feeds [event] to the velocity tracker in screen coordinates, since
     *  [bubbleWindow] moves with the finger. */
    private fun trackVelocity(event: MotionEvent) {
        val screenEvent = MotionEvent.obtain(event)
        screenEvent.setLocation(event.rawX, event.rawY)
        velocityTracker?.addMovement(screenEvent)
        screenEvent.recycle()
    }

    /**
     * Cancels a drag without a fling: restores the scale and spring
     * configs, hides the close target and snaps the bubble to an edge.
     */
    private fun cancelDrag() {
        val top = topChatHead ?: return
        val wasDragging = moving
        moving = false
        captured = false
        velocityTracker?.recycle()
        velocityTracker = null
        close.springScale.endValue = 0.0
        close.hide()
        top.scaleX = 1f
        top.scaleY = 1f
        top.springX.springConfig = SpringConfigs.NOT_DRAGGING
        top.springY.springConfig = SpringConfigs.NOT_DRAGGING
        if (!wasDragging || toggled) return
        wasMoving = true
        val (snapX, snapRight) = ChatHeadSnapResolver.resolve(top.springX.currentValue, top.width)
        top.springX.endValue = snapX
        top.springY.endValue = top.y.toDouble()
        isOnRight = snapRight
        positionDirty = true
        FloatyContentJobService.instance?.notifyChatHeadDragEnd(
            top.id,
            top.springX.currentValue,
            top.springY.currentValue,
        )
    }

    override fun onTouch(v: View?, event: MotionEvent?): Boolean {
        val metrics = WindowManagerHelper.getScreenSize()
        if (topChatHead == null) return true
        if (event == null) return true
        getLocationOnScreen(windowOrigin)
        val touchX = event.rawX - windowOrigin[0]
        val touchY = event.rawY - windowOrigin[1]
        when (event.actionMasked) {
            MotionEvent.ACTION_DOWN -> {
                topChatHead?.let {
                    initialX = it.springX.currentValue.toFloat()
                    initialY = it.springY.currentValue.toFloat()
                    initialTouchX = event.rawX
                    initialTouchY = event.rawY
                    wasMoving = false
                    collapsing = false
                    blockAnim = false
                    it.scaleX = 0.9f
                    it.scaleY = 0.9f
                    it.springX.springConfig = SpringConfigs.DRAGGING
                    it.springY.springConfig = SpringConfigs.DRAGGING
                    it.springX.setAtRest()
                    it.springY.setAtRest()
                }
                when (velocityTracker) {
                    null -> velocityTracker = VelocityTracker.obtain()
                    else -> velocityTracker?.clear()
                }
                trackVelocity(event)
            }
            MotionEvent.ACTION_UP -> {
                if (moving) wasMoving = true
                uiHandler.postDelayed({
                    close.hide()
                    if (captured) {
                        hideChatHeads(true)
                    }
                }, CLOSE_DELAY_MS)
                if (captured) return true
                if (!moving) {
                    if (!toggled) {
                        OverlayConfig.logD { "EXPAND: toggled=false, entering expand flow. topChatHead=${topChatHead?.id}, chatHeads.size=${chatHeads.size}" }
                        performExpand()
                    } else {
                        OverlayConfig.logD { "EXPAND: toggled=true, already expanded, skipping" }
                    }
                } else if (!toggled) {
                    moving = false
                    positionDirty = true
                    val vt = velocityTracker ?: return true
                    trackVelocity(event)
                    vt.computeCurrentVelocity(VELOCITY_UNITS_PX_PER_SECOND)
                    var xVelocity = vt.xVelocity * SPRING_VELOCITY_SCALE
                    val yVelocity = vt.yVelocity * SPRING_VELOCITY_SCALE
                    var maxVelocityX = 0.0
                    vt.recycle()
                    velocityTracker = null

                    FloatyContentJobService.instance?.notifyChatHeadDragEnd(
                        topChatHead?.id ?: "default",
                        topChatHead?.springX?.currentValue ?: 0.0,
                        topChatHead?.springY?.currentValue ?: 0.0,
                    )

                    if (xVelocity < -FLING_VELOCITY_THRESHOLD) {
                        val newVelocity = ((-topChatHead!!.springX.currentValue -  CHAT_HEAD_OUT_OF_SCREEN_X) * SpringConfigs.DRAGGING.friction)
                        maxVelocityX = newVelocity - 5000
                        if (xVelocity > maxVelocityX)
                            xVelocity = newVelocity - 500
                    } else if (xVelocity > FLING_VELOCITY_THRESHOLD) {
                        val newVelocity = ((metrics.widthPixels - topChatHead!!.springX.currentValue - topChatHead!!.width + CHAT_HEAD_OUT_OF_SCREEN_X) * SpringConfigs.DRAGGING.friction)
                        maxVelocityX = newVelocity + 5000
                        if (maxVelocityX > xVelocity)
                            xVelocity = newVelocity + 500
                    } else if (abs(yVelocity) > DIRECTIONAL_SNAP_VELOCITY) {
                        topChatHead!!.springX.springConfig = SpringConfigs.NOT_DRAGGING
                        val (snapX, snapRight) = ChatHeadSnapResolver.resolve(
                            topChatHead!!.springX.currentValue,
                            topChatHead!!.width,
                        )
                        topChatHead!!.springX.endValue = snapX
                        isOnRight = snapRight
                    } else {
                        topChatHead!!.springX.springConfig = SpringConfigs.NOT_DRAGGING
                        topChatHead!!.springY.springConfig = SpringConfigs.NOT_DRAGGING
                        val (snapX, snapRight) = ChatHeadSnapResolver.resolve(
                            topChatHead!!.springX.currentValue,
                            topChatHead!!.width,
                        )
                        topChatHead!!.springX.endValue = snapX
                        topChatHead!!.springY.endValue = topChatHead!!.y.toDouble()
                        isOnRight = snapRight
                    }
                    if (xVelocity < 0) {
                        topChatHead!!.springX.velocity = max(xVelocity, maxVelocityX)
                    } else {
                        topChatHead!!.springX.velocity = min(xVelocity, maxVelocityX)
                    }
                    initialVelocityX = topChatHead!!.springX.velocity
                    initialVelocityY = topChatHead!!.springY.velocity
                    topChatHead!!.springY.velocity = yVelocity
                }
                topChatHead!!.scaleX = 1f
                topChatHead!!.scaleY = 1f
            }
            MotionEvent.ACTION_CANCEL -> cancelDrag()
            MotionEvent.ACTION_MOVE -> {
                if (distance(initialTouchX, event.rawX, initialTouchY, event.rawY) > CHAT_HEAD_DRAG_TOLERANCE.pow(2)) {
                    if (!moving) {
                        wake()
                        close.show()
                        announceForAccessibility("Dragging chat bubble")
                        FloatyContentJobService.instance?.notifyChatHeadDragStart(
                            topChatHead?.id ?: "default",
                            topChatHead?.springX?.currentValue ?: 0.0,
                            topChatHead?.springY?.currentValue ?: 0.0,
                        )
                    }
                    moving = true
                }
                trackVelocity(event)
                if (moving) {
                    val overlayWidth = overlayWidthPx()
                    val overlayHeight = overlayHeightPx()
                    close.springX.endValue = (overlayWidth / 2) + (((touchX + topChatHead!!.width / 2) / 7) - overlayWidth / 2 / 7) - close.width.toDouble() / 2
                    close.springY.endValue = (overlayHeight - CLOSE_SIZE) + max(((touchY + close.height / 2) / 10) - overlayHeight / 10, -WindowManagerHelper.dpToPx(30f).toFloat()) - WindowManagerHelper.dpToPx(60f).toDouble()
                    if (distance(close.x + close.width / 2, touchX, close.y + close.height / 2, touchY) < CLOSE_CAPTURE_DISTANCE * CLOSE_CAPTURE_DISTANCE) {
                        topChatHead!!.springX.springConfig = SpringConfigs.CAPTURING
                        topChatHead!!.springY.springConfig = SpringConfigs.CAPTURING
                        close.springScale.endValue = CLOSE_ADDITIONAL_SIZE.toDouble()
                        captured = true
                    } else if (captured) {
                        topChatHead!!.springX.springConfig = SpringConfigs.CAPTURING
                        topChatHead!!.springY.springConfig = SpringConfigs.CAPTURING
                        close.springScale.endValue = 0.0
                        topChatHead!!.springX.endValue = initialX + (event.rawX - initialTouchX).toDouble()
                        topChatHead!!.springY.endValue = initialY + (event.rawY - initialTouchY).toDouble()
                        captured = false
                        movingOutOfClose = true
                        uiHandler.postDelayed({ movingOutOfClose = false }, MOVING_OUT_OF_CLOSE_MS)
                    } else if (!movingOutOfClose) {
                        topChatHead!!.springX.springConfig = SpringConfigs.DRAGGING
                        topChatHead!!.springY.springConfig = SpringConfigs.DRAGGING
                        topChatHead!!.springX.currentValue = initialX + (event.rawX - initialTouchX).toDouble()
                        topChatHead!!.springY.currentValue = initialY + (event.rawY - initialTouchY).toDouble()
                    }
                }
            }
        }
        return true
    }
}
