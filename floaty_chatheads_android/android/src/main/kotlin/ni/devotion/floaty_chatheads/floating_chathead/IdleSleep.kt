package ni.devotion.floaty_chatheads.floating_chathead

import android.os.Handler
import android.view.View
import android.view.accessibility.AccessibilityManager

/**
 * Sets the [ChatHeads] root to GONE while the overlay is collapsed and
 * nothing in it moves, so the full-screen window has no surface, costs
 * nothing to compose and cannot obscure touches; [wake] shows it again.
 * While TalkBack explores by touch the root stays visible, because the
 * bubble views in it carry the labels TalkBack reads.
 */
internal class IdleSleep(private val root: ChatHeads, private val handler: Handler) {
    private companion object {
        /** Delay before an idle check after a change that fires no spring rest. */
        const val SLEEP_CHECK_DELAY_MS = 300L
    }

    private val check = Runnable { sleepIfIdle() }

    private val accessibility: AccessibilityManager? =
        root.context.getSystemService(AccessibilityManager::class.java)

    private val talkBack = AccessibilityManager.TouchExplorationStateChangeListener { enabled ->
        if (enabled) wake() else scheduleCheck()
    }

    /** True while the root is GONE. */
    private var asleep = false

    /** Starts following TalkBack, so turning it on shows the labeled bubbles. */
    fun start() {
        accessibility?.addTouchExplorationStateChangeListener(talkBack)
    }

    /** Stops following TalkBack and drops a pending idle check. */
    fun stop() {
        handler.removeCallbacks(check)
        accessibility?.removeTouchExplorationStateChangeListener(talkBack)
    }

    /** Shows the root again after [sleepIfIdle] hid it. */
    fun wake() {
        handler.removeCallbacks(check)
        if (!asleep) return
        asleep = false
        root.visibility = View.VISIBLE
    }

    /** Hides the root while the overlay is collapsed and nothing in it moves. */
    fun sleepIfIdle() {
        if (asleep || !isIdle()) return
        asleep = true
        root.visibility = View.GONE
    }

    /** Runs [sleepIfIdle] after a short delay, for changes that fire no spring rest. */
    fun scheduleCheck() {
        handler.removeCallbacks(check)
        handler.postDelayed(check, SLEEP_CHECK_DELAY_MS)
    }

    private fun isIdle(): Boolean {
        val top = root.topChatHead ?: return false
        val state = root.state
        if (state.expanded || state.moving || state.captured) return false
        if (root.content.visibility != View.GONE || !root.closeTarget.isSettledHidden) return false
        if (!top.springX.isAtRest || !top.springY.isAtRest) return false
        if (root.host.settings.debugMode) return false
        return accessibility?.isTouchExplorationEnabled != true
    }
}
