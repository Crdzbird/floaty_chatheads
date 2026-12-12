package com.example.verygoodcore.example

import android.accessibilityservice.AccessibilityServiceInfo
import android.app.UiAutomation
import android.content.Context
import android.content.Intent
import android.graphics.PointF
import android.graphics.Rect
import android.os.Build
import android.os.ParcelFileDescriptor
import android.os.SystemClock
import android.provider.Settings
import android.view.InputDevice
import android.view.MotionEvent
import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityManager
import android.view.accessibility.AccessibilityNodeInfo
import androidx.test.platform.app.InstrumentationRegistry
import org.junit.Assert.fail
import org.junit.Assume.assumeTrue
import java.util.concurrent.CopyOnWriteArrayList

/**
 * Reads the example app's accessibility tree, chathead windows included,
 * and the announcements it makes, the way TalkBack sees them. Drives the
 * app only through accessibility actions and injected touches.
 */
class OverlayAccessibility {
    private val instrumentation = InstrumentationRegistry.getInstrumentation()
    private val context: Context = instrumentation.targetContext
    val automation: UiAutomation =
        instrumentation.getUiAutomation(UiAutomation.FLAG_DONT_SUPPRESS_ACCESSIBILITY_SERVICES)
    private val announcements = CopyOnWriteArrayList<String>()

    /** Grants the overlay permission on an emulator and opens the gallery. */
    fun launch() {
        setTouchExploration(false)
        automation.setOnAccessibilityEventListener { event ->
            if (event.eventType == AccessibilityEvent.TYPE_ANNOUNCEMENT) {
                announcements += event.text.joinToString(" ")
            }
        }
        if (isEmulator()) {
            shell("appops set ${context.packageName} SYSTEM_ALERT_WINDOW allow")
        }
        assumeTrue("Overlay permission missing", Settings.canDrawOverlays(context))
        val intent = context.packageManager.getLaunchIntentForPackage(context.packageName)!!
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TASK)
        context.startActivity(intent)
        waitFor("gallery", LAUNCH_TIMEOUT_MS) { label(it) == "Floaty Chathead Examples" }
    }

    /** Turns TalkBack's touch exploration on or off for this connection. */
    fun setTouchExploration(on: Boolean) {
        val info = automation.serviceInfo
        val base = info.flags or
            AccessibilityServiceInfo.FLAG_RETRIEVE_INTERACTIVE_WINDOWS or
            AccessibilityServiceInfo.FLAG_INCLUDE_NOT_IMPORTANT_VIEWS
        val touch = AccessibilityServiceInfo.FLAG_REQUEST_TOUCH_EXPLORATION_MODE
        info.flags = if (on) base or touch else base and touch.inv()
        automation.serviceInfo = info
        val manager = context.getSystemService(AccessibilityManager::class.java)
        val end = SystemClock.uptimeMillis() + TIMEOUT_MS
        while (manager.isTouchExplorationEnabled != on && SystemClock.uptimeMillis() < end) {
            SystemClock.sleep(POLL_MS)
        }
        assumeTrue("Touch exploration did not turn $on", manager.isTouchExplorationEnabled == on)
    }

    /** Every node of every window, chathead overlays included. */
    fun nodes(): List<AccessibilityNodeInfo> {
        val out = ArrayList<AccessibilityNodeInfo>()
        fun walk(node: AccessibilityNodeInfo) {
            out += node
            for (i in 0 until node.childCount) node.getChild(i)?.let(::walk)
        }
        automation.windows.mapNotNull { it.root }.forEach(::walk)
        return out
    }

    /** The first node matching [match], waiting up to [timeoutMs]. */
    fun waitFor(
        what: String,
        timeoutMs: Long = TIMEOUT_MS,
        match: (AccessibilityNodeInfo) -> Boolean,
    ): AccessibilityNodeInfo {
        val end = SystemClock.uptimeMillis() + timeoutMs
        while (SystemClock.uptimeMillis() < end) {
            nodes().firstOrNull(match)?.let { return it }
            SystemClock.sleep(POLL_MS)
        }
        fail("No node for $what. Seen: " + nodes().map(::label).filter { it.isNotEmpty() })
        throw IllegalStateException()
    }

    /** Waits until no node matches [match]. */
    fun waitGone(what: String, match: (AccessibilityNodeInfo) -> Boolean) {
        val end = SystemClock.uptimeMillis() + TIMEOUT_MS
        while (SystemClock.uptimeMillis() < end) {
            if (nodes().none(match)) return
            SystemClock.sleep(POLL_MS)
        }
        fail("Still showing: $what")
    }

    /** Clicks the Flutter button or list entry whose label starts with [text]. */
    fun tap(text: String) {
        val node = waitFor(text) { label(it) == text || label(it).startsWith("$text\n") }
        node.performAction(AccessibilityNodeInfo.ACTION_CLICK)
    }

    /** Scrolls the gallery down, then back up, until [title] shows, then opens it. */
    fun openExample(title: String) {
        val directions = listOf(
            AccessibilityNodeInfo.ACTION_SCROLL_FORWARD,
            AccessibilityNodeInfo.ACTION_SCROLL_BACKWARD,
        )
        for (direction in directions) {
            repeat(MAX_SCROLLS) {
                if (nodes().any { label(it).startsWith(title) }) return tap(title)
                nodes().firstOrNull { it.isScrollable }?.performAction(direction)
                SystemClock.sleep(SCROLL_SETTLE_MS)
            }
        }
        tap(title)
    }

    /** Waits until [text] is announced, and consumes that announcement. */
    fun awaitAnnouncement(text: String) {
        val end = SystemClock.uptimeMillis() + TIMEOUT_MS
        while (SystemClock.uptimeMillis() < end) {
            if (announcements.remove(text)) return
            SystemClock.sleep(POLL_MS)
        }
        fail("Not announced: $text. Heard: $announcements")
    }

    /** Label of the action [id] on [node], or null. */
    fun actionLabel(node: AccessibilityNodeInfo, id: Int): String? =
        node.actionList.firstOrNull { it.id == id }?.label?.toString()

    /** Screen bounds of [node]. */
    fun bounds(node: AccessibilityNodeInfo): Rect = Rect().also(node::getBoundsInScreen)

    /**
     * Where the close target settles while dragging: centered, near the
     * bottom of the screen.
     */
    fun closeTargetCenter(): PointF {
        val metrics = context.resources.displayMetrics
        return PointF(metrics.widthPixels / 2f, metrics.heightPixels - CLOSE_TARGET_LIFT_DP * metrics.density)
    }

    /** Sends one touch event at ([x], [y]) in a gesture that began at [downTime]. */
    fun touch(action: Int, x: Float, y: Float, downTime: Long) {
        val event = MotionEvent.obtain(downTime, SystemClock.uptimeMillis(), action, x, y, 0)
        event.source = InputDevice.SOURCE_TOUCHSCREEN
        automation.injectInputEvent(event, true)
        event.recycle()
    }

    /** Stops listening and turns touch exploration off. */
    fun finish() {
        automation.setOnAccessibilityEventListener(null)
        val info = automation.serviceInfo
        info.flags = info.flags and AccessibilityServiceInfo.FLAG_REQUEST_TOUCH_EXPLORATION_MODE.inv()
        automation.serviceInfo = info
    }

    private fun shell(command: String) {
        ParcelFileDescriptor.AutoCloseInputStream(automation.executeShellCommand(command)).use { it.readBytes() }
    }

    private fun isEmulator(): Boolean =
        Build.FINGERPRINT.contains("generic") || Build.HARDWARE in setOf("ranchu", "goldfish")

    companion object {
        const val TIMEOUT_MS = 10_000L
        private const val LAUNCH_TIMEOUT_MS = 40_000L
        private const val POLL_MS = 150L
        private const val SCROLL_SETTLE_MS = 400L
        private const val MAX_SCROLLS = 15
        private const val CLOSE_TARGET_LIFT_DP = 110f

        /** Content description, or text when there is none. */
        fun label(node: AccessibilityNodeInfo): String =
            (node.contentDescription ?: node.text)?.toString().orEmpty()
    }
}
