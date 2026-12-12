package ni.devotion.floaty_chatheads.floating_chathead

import android.annotation.SuppressLint
import android.content.Context
import android.graphics.Bitmap
import android.os.Handler
import android.os.Looper
import android.view.KeyEvent
import android.view.MotionEvent
import android.view.View
import android.widget.FrameLayout
import ni.devotion.floaty_chatheads.FlutterContentPanel
import ni.devotion.floaty_chatheads.floating_chathead.ChatHeadMetrics.CHAT_HEAD_EXPANDED_MARGIN_TOP
import ni.devotion.floaty_chatheads.floating_chathead.spring.Spring
import ni.devotion.floaty_chatheads.floating_chathead.spring.SpringSystem
import ni.devotion.floaty_chatheads.floating_chathead.spring.SpringSystemListener
import ni.devotion.floaty_chatheads.utils.FloatyLog

/**
 * Full-screen overlay window holding the bubbles' views, the content
 * panel and the close target. The collapsed bubbles are drawn by the
 * separate [BubbleWindow], whose touches go to [CollapsedDragController].
 *
 * While collapsed and idle this window's root is set to GONE by
 * [IdleSleep]. It is shown again when a drag passes the touch slop, on
 * expand, when a bubble is added and when the screen size changes.
 */
@SuppressLint("ViewConstructor")
internal class ChatHeads(context: Context, val host: ChatHeadsHost) : FrameLayout(context) {
    /** Spring system shared by every bubble, the close target and the panel. */
    val springSystem: SpringSystem = SpringSystem.create()

    /** Runs this window's delayed work; cleared in [cleanup]. */
    private val uiHandler = Handler(Looper.getMainLooper())

    val state = ChatHeadsState()
    val stack = HeadStack(state)
    val idle = IdleSleep(this, uiHandler)
    val bounds = OverlayBounds(this)

    /** Pops the overlay's routes, then collapses, on Back while expanded. */
    private val backHandler = OverlayBackHandler(this) { if (state.expanded) collapse() }
    private val bubbleWindow = BubbleWindow(this)
    private val router = WindowRouter(this, bubbleWindow, host)
    val content = FlutterContentPanel(context, { host.settings.semantics }, springSystem)
    val closeTarget = CloseTarget(this)
    val closeCapture = CloseCapture(this, closeTarget, uiHandler)
    private val throwSettler = ThrowSettler(this)
    private val positionStore = ChatHeadPositionStore(context) { host.settings.persistPosition }
    private val layoutMetrics = ExpandedLayout.Metrics(
        ChatHeadMetrics.CHAT_HEAD_SIZE,
        CHAT_HEAD_EXPANDED_MARGIN_TOP,
        ChatHeadMetrics.CHAT_HEAD_EXPANDED_PADDING,
        ChatHeadMetrics.BOTTOM_GAP,
    )
    private var debugOverlayView: DebugOverlayView? = null

    /** Pushes the bubble window move once per frame, after the springs advanced. */
    private val frameListener = object : SpringSystemListener {
        override fun onBeforeIntegrate(springSystem: SpringSystem) {}

        override fun onAfterIntegrate(springSystem: SpringSystem) {
            bubbleWindow.flush()
        }
    }

    val expanded: Boolean get() = state.expanded
    val captured: Boolean get() = state.captured
    val heads: List<ChatHead> get() = stack.heads
    val topChatHead: ChatHead? get() = stack.top

    init {
        context.setTheme(android.R.style.Theme_DeviceDefault_Light_NoActionBar)
        router.attach()
        addView(content)
        content.onHidden = { idle.sleepIfIdle() }
        idle.start()
        springSystem.addListener(frameListener)
        if (host.settings.debugMode) debugOverlayView = DebugOverlayView(this)
        bubbleWindow.setOnTouchListener(CollapsedDragController(this))
        setOnTouchListener { v, event ->
            v.performClick()
            if (event.action == MotionEvent.ACTION_UP && v == this) collapse()
            false
        }
    }

    fun screenSize(): ScreenSize = WindowManagerHelper.getScreenSize(host.windowManager)

    /** Sends [head] to the edge it snaps to from where it is now. */
    fun snapToEdge(head: ChatHead) {
        val snap = ChatHeadSnapResolver.resolve(
            head.springX.currentValue,
            head.width,
            screenSize().widthPixels,
            snapOffsetPx(),
            host.settings.snapEdge,
        )
        head.springX.endValue = snap.endX
        state.onRight = snap.onRight
    }

    private fun snapOffsetPx(): Int =
        ChatHeadSnapResolver.snapOffsetPx(host.settings.snapMargin, WindowManagerHelper::dpToPx)

    /**
     * Re-places the bubbles after a rotation or window resize. The root
     * is shown so it is laid out at the new size, and [onSizeChanged]
     * then moves the bubbles.
     */
    fun onScreenChanged() {
        if (topChatHead == null) return
        idle.wake()
        requestLayout()
        idle.scheduleCheck()
    }

    override fun dispatchKeyEvent(event: KeyEvent): Boolean {
        if (state.expanded && backHandler.onKey(event)) return true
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
        closeTarget.refit()
        val top = topChatHead ?: return
        if (state.expanded) return relayoutExpanded(top)
        if (state.moving || width <= 0 || height <= 0) return
        val target = ChatHeadSnapResolver.reflow(
            top.springX.currentValue,
            top.springY.currentValue,
            top.width,
            top.height,
            ScreenSize(width, height),
            snapOffsetPx(),
            host.settings.snapEdge,
            state.onRight,
        )
        state.onRight = target.onRight
        state.initialY = target.y.toFloat()
        top.springX.currentValue = target.x
        top.springY.currentValue = target.y
        state.positionDirty = true
        onBubbleChanged(contentChanged = false)
        onHeadAtRest(top)
    }

    /** Moves the expanded row and the panel to fit the current overlay size. */
    private fun relayoutExpanded(top: ChatHead) {
        state.anchor = resolveAnchor()
        val rowY = expandedRowY()
        heads.forEachIndexed { index, it ->
            it.springY.endValue = rowY
            it.springX.endValue = expandedRowX(index, it.width)
        }
        positionPanel(top, atTarget = true)
    }

    /** Sends the top bubble back to its edge at the Y of the last touch. */
    private fun fixPositions() {
        val top = topChatHead ?: return
        top.springX.endValue = ChatHeadSnapResolver.sideX(
            state.onRight,
            top.width,
            screenSize().widthPixels,
            snapOffsetPx(),
        )
        top.springY.endValue = state.initialY.toDouble()
        state.positionDirty = true
        onHeadAtRest(top)
    }

    fun add(id: String = "default", icon: Bitmap? = null, label: String? = null): ChatHead {
        FloatyLog.d { "add() id=$id, entranceAnim=${host.settings.entranceAnimation}, childCount=$childCount" }
        idle.wake()
        heads.forEach { it.visibility = View.VISIBLE }
        val chatHead = ChatHead(this, id = id, iconBitmap = icon, label = label)
        val previousTop = topChatHead
        stack.heads.add(chatHead)
        val saved = positionStore.load()
        var x = -snapOffsetPx().toDouble()
        var y = 0.0
        if (saved != null && previousTop == null) {
            x = saved.x.toDouble()
            y = saved.y.toDouble()
            state.onRight = saved.onRight
            state.initialY = saved.y
        } else if (previousTop != null) {
            x = previousTop.springX.currentValue
            y = previousTop.springY.currentValue
        }
        stack.setTop(chatHead)
        stack.rebuildChains()
        state.blockAnim = true
        heads.forEachIndexed { index, element ->
            element.springX.currentValue = x + stack.stackOffset(index)
            element.springY.currentValue = y
        }
        EntranceAnimator.play(this, chatHead, x)
        router.enableBubbleTouch()
        onBubbleChanged()
        idle.scheduleCheck()
        return chatHead
    }

    fun collapse() {
        state.expanded = false
        state.collapsing = true
        fixPositions()
        val activeId = stack.active?.id ?: topChatHead?.id ?: "default"
        heads.forEach { it.isActive = false }
        content.hideContent()
        backHandler.unregister()
        router.route(expanded = false)
        redrawBubbles()
        announceForAccessibility(host.settings.semantics.collapsedAnnouncement)
        topChatHead?.requestFocus()
        host.onChatHeadCollapsed(activeId)
    }

    fun changeContent() {
        val chatHead = stack.active ?: return
        host.onChatHeadTapped(chatHead.id)
    }

    fun remove(id: String) {
        val chatHead = stack.find(id) ?: return
        val wasActive = chatHead.isActive
        val wasTop = chatHead.isTop
        stack.heads.remove(chatHead)
        removeView(chatHead)
        chatHead.destroySprings()
        if (heads.isEmpty()) {
            host.onAllChatHeadsClosed()
            return
        }
        if (wasTop || wasActive) {
            val newTop = heads.last()
            stack.setTop(newTop)
            if (wasActive) {
                newTop.isActive = true
                changeContent()
            }
        }
        stack.rebuildChains()
        fixPositions()
        onBubbleChanged()
        idle.scheduleCheck()
    }

    /**
     * Keeps [bubbleWindow] on the collapsed stack. Called whenever a bubble
     * moves, scales, fades or redraws; [contentChanged] is false for pure
     * moves, which do not need a redraw.
     */
    fun onBubbleChanged(contentChanged: Boolean = true) {
        if (state.expanded) return
        val top = topChatHead ?: return
        bubbleWindow.follow(top, heads.size, state.onRight, contentChanged)
    }

    /**
     * Called when a spring of [head] comes to rest. Once the top bubble
     * rests while collapsed this clears a stale collapse, saves a changed
     * position and lets the window sleep.
     */
    fun onHeadAtRest(head: ChatHead) {
        val top = topChatHead ?: return
        if (head !== top || state.expanded) return
        if (!top.springX.isAtRest || !top.springY.isAtRest) return
        state.collapsing = false
        if (state.positionDirty && !state.moving && !state.captured) {
            state.positionDirty = false
            positionStore.save(top.springX.currentValue, top.springY.currentValue, state.onRight)
        }
        idle.sleepIfIdle()
    }

    /** Moves bubble drawing between [bubbleWindow] and this window after a collapse or expand. */
    private fun redrawBubbles() {
        heads.forEach { it.invalidate() }
        bubbleWindow.invalidate()
    }

    /**
     * Cancels pending callbacks, destroys every spring and removes the
     * bubble window that lives outside this view.
     */
    fun cleanup() {
        idle.stop()
        uiHandler.removeCallbacksAndMessages(null)
        backHandler.unregister()
        debugOverlayView?.stop()
        debugOverlayView = null
        stack.destroy()
        closeTarget.destroySprings()
        content.release()
        springSystem.removeAllListeners()
        router.detachBubble()
    }

    /** Programmatically expand the chathead and show the content panel. */
    fun expand() {
        FloatyLog.d { "expand() called. expanded=${state.expanded}, topChatHead=${topChatHead?.id}" }
        if (state.expanded || topChatHead == null) return
        performExpand()
    }

    /**
     * Snaps the bubbles into the anchored row, makes the overlay
     * touchable, and starts the content reveal together with the expand
     * springs. Callers must ensure the overlay is collapsed and has a top
     * bubble.
     */
    fun performExpand() {
        idle.wake()
        state.expanded = true
        state.collapsing = false
        state.anchor = resolveAnchor()
        val rowY = expandedRowY()
        heads.forEachIndexed { index, it ->
            it.springX.springConfig = SpringConfigs.NOT_DRAGGING
            it.springY.springConfig = SpringConfigs.NOT_DRAGGING
            it.springY.endValue = rowY
            it.springX.endValue = expandedRowX(index, it.width)
        }
        router.route(expanded = true)
        backHandler.register()
        redrawBubbles()
        val top = topChatHead!!
        top.isActive = true
        changeContent()
        FloatyLog.d { "EXPAND: anchor=${state.anchor}, rowY=$rowY, showing content" }
        content.showContent()
        positionPanel(top)
        announceForAccessibility(host.settings.semantics.expandedAnnouncement)
        host.onChatHeadExpanded(top.id)
    }

    /** X position of the bubble at [index] in the expanded row (right-aligned). */
    fun expandedRowX(index: Int, bubbleWidth: Int): Double =
        ExpandedLayout.rowX(index, heads.size, bubbleWidth, bounds.width(), layoutMetrics)

    /** Y position of the expanded bubble row for the resolved anchor. */
    fun expandedRowY(): Double = ExpandedLayout.rowY(state.anchor, bounds.height(), layoutMetrics)

    private fun resolveAnchor() = ExpandedLayout.resolveAnchor(
        host.settings.panelAnchor,
        bounds.panelHeight(),
        bounds.height(),
        layoutMetrics,
    )

    /** Replace the icon bitmap of a specific chathead. */
    fun updateChatHeadIcon(id: String, bitmap: Bitmap) {
        val target = stack.find(id) ?: topChatHead
        target?.updateIcon(bitmap)
    }

    /** Update the badge count on the top chathead (or a specific chathead by id). */
    fun updateBadge(count: Int, id: String? = null) {
        val target = if (id != null) stack.find(id) else topChatHead
        target?.badgeCount = count
    }

    fun onSpringUpdate(chatHead: ChatHead, spring: Spring, totalVelocity: Int) {
        val top = topChatHead ?: return
        stack.followTop(chatHead, spring)
        val drivesPanel = if (state.collapsing) chatHead === top else chatHead.isActive
        if (drivesPanel && content.visibility != View.GONE) {
            positionPanel(chatHead)
            if (state.expanded && totalVelocity % 100 == 0) {
                FloatyLog.d {
                    "onSpringUpdate: content.x=${content.x}, content.y=${content.y}, " +
                        "anchor=${state.anchor}, content.visibility=${content.visibility}, " +
                        "content.scale=${content.scaleX}, content.w=${content.width}, content.h=${content.height}"
                }
            }
        }
        closeCapture.captureIfNear(top)
        throwSettler.onSpringUpdate(chatHead, spring)
    }

    /**
     * Places the panel next to [anchor] for the resolved panel anchor, at
     * the bubble's current position or, with [atTarget], where its springs
     * are heading.
     */
    private fun positionPanel(anchor: ChatHead, atTarget: Boolean = false) {
        val x = if (atTarget) anchor.springX.endValue else anchor.springX.currentValue
        val y = if (atTarget) anchor.springY.endValue else anchor.springY.currentValue
        val frame = ExpandedLayout.panelFrame(
            x.toFloat(),
            y.toFloat(),
            anchor.width,
            anchor.height,
            bounds.panelWidth(),
            bounds.panelHeight(),
            bounds.width(),
            bounds.height(),
            state.anchor,
            CHAT_HEAD_EXPANDED_MARGIN_TOP,
        )
        content.x = frame.x
        content.y = frame.y
        content.pivotX = frame.pivotX
        content.pivotY = frame.pivotY
    }
}
