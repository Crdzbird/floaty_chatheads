package ni.devotion.floaty_chatheads.session

import kotlin.test.assertEquals
import org.junit.jupiter.api.Test

class OverlaySemanticsTest {
    @Test
    fun defaultsReadLikeTheBuiltInText() {
        val semantics = OverlaySemantics()
        assertEquals("Chat bubble default", semantics.bubbleDescription("default", null, 0))
        assertEquals("Chat bubble a, 3 new messages", semantics.bubbleDescription("a", null, 3))
    }

    @Test
    fun badgeTextReplacesEveryCountPlaceholder() {
        val semantics = OverlaySemantics(badge = "{count} unread, {count} total")
        assertEquals("7 unread, 7 total", semantics.badgeText(7))
        assertEquals("no count", OverlaySemantics(badge = "no count").badgeText(2))
    }

    @Test
    fun headLabelWinsOverTheConfigLabelAndTheDefault() {
        val semantics = OverlaySemantics(label = "Support chat")
        assertEquals("Chat with Ana", semantics.bubbleLabel("ana", "Chat with Ana"))
        assertEquals("Support chat", semantics.bubbleLabel("ana", null))
        assertEquals("Chat bubble ana", OverlaySemantics().bubbleLabel("ana", null))
    }

    @Test
    fun aCustomLabelReplacesTheWholeDefaultAndKeepsTheBadge() {
        val semantics = OverlaySemantics(label = "Support chat", badge = "{count} unread")
        assertEquals("Support chat", semantics.bubbleDescription("x", null, 0))
        assertEquals("Support chat, 2 unread", semantics.bubbleDescription("x", null, 2))
        assertEquals("Ana, 2 unread", semantics.bubbleDescription("x", "Ana", 2))
    }
}
