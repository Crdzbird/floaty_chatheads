package com.example.verygoodcore.example

import android.accessibilityservice.AccessibilityService
import android.os.SystemClock
import android.view.MotionEvent
import android.view.accessibility.AccessibilityNodeInfo.ACTION_CLICK
import android.view.accessibility.AccessibilityNodeInfo.ACTION_DISMISS
import androidx.core.view.accessibility.AccessibilityNodeInfoCompat
import com.example.verygoodcore.example.OverlayAccessibility.Companion.label
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test

/**
 * Checks on a device the text TalkBack reads for the chathead, with the
 * Accessibility example's custom semantics and with the
 * built-in text of the Basic example.
 */
class OverlaySemanticsTest {
    private val a11y = OverlayAccessibility()

    @Before
    fun setUp() = a11y.launch()

    @After
    fun tearDown() = a11y.finish()

    @Test
    fun customTextIsReadAndEveryActionWorks() {
        a11y.openExample("Accessibility / TalkBack")
        a11y.tap("Launch")
        SystemClock.sleep(IDLE_MS)
        a11y.setTouchExploration(true)
        val bubble = a11y.waitFor("custom bubble") { label(it) == "Support chat, 2 unread messages" }
        assertEquals("Double tap to open the conversation", AccessibilityNodeInfoCompat.wrap(bubble).hintText)
        assertEquals("Open support chat", a11y.actionLabel(bubble, ACTION_CLICK))
        assertEquals("Dismiss support chat", a11y.actionLabel(bubble, ACTION_DISMISS))

        bubble.performAction(ACTION_CLICK)
        a11y.awaitAnnouncement("Support chat opened")
        a11y.waitFor("panel") { label(it) == "Support conversation" }
        val open = a11y.waitFor("open bubble") { label(it).startsWith("Support chat,") }
        assertEquals("Minimize support chat", a11y.actionLabel(open, ACTION_CLICK))

        open.performAction(ACTION_CLICK)
        a11y.awaitAnnouncement("Support chat minimized")
        a11y.awaitAnnouncement("Support conversation hidden")

        val reopen = a11y.waitFor("collapsed bubble") {
            label(it).startsWith("Support chat,") && a11y.actionLabel(it, ACTION_CLICK) == "Open support chat"
        }
        assertTrue(reopen.performAction(ACTION_CLICK))
        a11y.awaitAnnouncement("Support chat opened")
        a11y.waitFor("focused panel") { label(it) == "Support conversation" && it.window?.isFocused == true }
        a11y.automation.performGlobalAction(AccessibilityService.GLOBAL_ACTION_BACK)
        a11y.awaitAnnouncement("Support chat minimized")

        val collapsed = a11y.waitFor("bubble to dismiss") {
            label(it).startsWith("Support chat,") && a11y.actionLabel(it, ACTION_CLICK) == "Open support chat"
        }
        assertTrue(collapsed.performAction(ACTION_DISMISS))
        a11y.waitGone("dismissed bubble") { label(it).startsWith("Support chat,") }
    }

    @Test
    fun dragAnnouncesAndLabelsTheCloseTarget() {
        a11y.openExample("Accessibility / TalkBack")
        a11y.tap("Launch")
        a11y.setTouchExploration(true)
        val start = a11y.bounds(a11y.waitFor("bubble") { label(it).startsWith("Support chat,") })
        a11y.setTouchExploration(false)
        SystemClock.sleep(IDLE_MS)

        val x = start.exactCenterX()
        val y = start.exactCenterY()
        val down = SystemClock.uptimeMillis()
        a11y.touch(MotionEvent.ACTION_DOWN, x, y, down)
        for (step in 1..DRAG_STEPS) {
            a11y.touch(MotionEvent.ACTION_MOVE, x, y + step * DRAG_STEP_PX, down)
            SystemClock.sleep(FRAME_MS)
        }
        a11y.awaitAnnouncement("Moving support chat")
        a11y.awaitAnnouncement("Dismiss area visible")
        val target = a11y.closeTargetCenter()
        for (step in 1..DRAG_STEPS) {
            val t = step.toFloat() / DRAG_STEPS
            a11y.touch(MotionEvent.ACTION_MOVE, x + (target.x - x) * t, y + (target.y - y) * t, down)
            SystemClock.sleep(FRAME_MS)
        }
        a11y.awaitAnnouncement("Dismiss area. Release to close the support chat.")
        a11y.touch(MotionEvent.ACTION_UP, target.x, target.y, down)
        a11y.waitGone("closed bubble") { label(it).startsWith("Support chat,") }
    }

    @Test
    fun addedBubblesReadTheirOwnLabels() {
        a11y.openExample("Multi-Chathead")
        a11y.setTouchExploration(true)
        a11y.tap("Show Chathead")
        a11y.waitFor("first bubble") { label(it).startsWith("Chat bubble") }
        a11y.tap("Add Bubble")
        a11y.tap("Add Bubble")
        val top = a11y.waitFor("collapsed stack") { label(it) == "Chat 2" }
        top.performAction(ACTION_CLICK)
        a11y.waitFor("Chat 1 in the row") { label(it) == "Chat 1" }
        a11y.waitFor("Chat 2 in the row") { label(it) == "Chat 2" }
        a11y.waitFor("first bubble in the row") { label(it).startsWith("Chat bubble") }
        a11y.waitFor("focused panel") { label(it) == "Chat content panel" && it.window?.isFocused == true }
        a11y.automation.performGlobalAction(AccessibilityService.GLOBAL_ACTION_BACK)
        a11y.waitGone("open row") { label(it) == "Chat 1" }
        a11y.tap("Close All")
        a11y.waitGone("bubbles") { label(it) == "Chat 2" }
    }

    @Test
    fun builtInTextIsReadWithoutSemantics() {
        a11y.openExample("Basic (Original)")
        a11y.setTouchExploration(true)
        a11y.tap("Show Chathead")
        val bubble = a11y.waitFor("default bubble") { label(it).startsWith("Chat bubble") }
        assertTrue(AccessibilityNodeInfoCompat.wrap(bubble).hintText.isNullOrEmpty())
        assertEquals("Expand chat", a11y.actionLabel(bubble, ACTION_CLICK))
        assertEquals("Close chat bubble", a11y.actionLabel(bubble, ACTION_DISMISS))

        bubble.performAction(ACTION_CLICK)
        a11y.awaitAnnouncement("Chat expanded")
        a11y.waitFor("default panel") { label(it) == "Chat content panel" }
        val open = a11y.waitFor("open default bubble") { label(it).startsWith("Chat bubble") }
        assertEquals("Collapse chat", a11y.actionLabel(open, ACTION_CLICK))
        open.performAction(ACTION_CLICK)
        a11y.awaitAnnouncement("Chat collapsed")
        a11y.awaitAnnouncement("Content panel hidden")

        val collapsed = a11y.waitFor("collapsed default bubble") {
            label(it).startsWith("Chat bubble") && a11y.actionLabel(it, ACTION_CLICK) == "Expand chat"
        }
        assertTrue(collapsed.performAction(ACTION_DISMISS))
        a11y.waitGone("default bubble") { label(it).startsWith("Chat bubble") }
    }

    private companion object {
        const val IDLE_MS = 1_500L
        const val DRAG_STEPS = 12
        const val DRAG_STEP_PX = 30f
        const val FRAME_MS = 16L
    }
}
