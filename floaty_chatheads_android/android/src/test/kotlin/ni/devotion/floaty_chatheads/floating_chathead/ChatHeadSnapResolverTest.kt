package ni.devotion.floaty_chatheads.floating_chathead

import ni.devotion.floaty_chatheads.utils.SnapEdge
import org.junit.jupiter.api.Test
import kotlin.test.assertEquals

class ChatHeadSnapResolverTest {
    private val screen = 1080
    private val width = 200

    @Test
    fun bothSnapsToTheNearestEdge() {
        val left = ChatHeadSnapResolver.resolve(100.0, width, screen, 30, SnapEdge.BOTH)
        val right = ChatHeadSnapResolver.resolve(700.0, width, screen, 30, SnapEdge.BOTH)
        assertEquals(ChatHeadSnapResolver.Snap(-30.0, onRight = false), left)
        assertEquals(ChatHeadSnapResolver.Snap(910.0, onRight = true), right)
    }

    @Test
    fun bothUsesTheBubbleCentre() {
        val snap = ChatHeadSnapResolver.resolve(440.0, width, screen, 0, SnapEdge.BOTH)
        assertEquals(true, snap.onRight)
    }

    @Test
    fun fixedEdgesIgnoreThePosition() {
        val left = ChatHeadSnapResolver.resolve(900.0, width, screen, 10, SnapEdge.LEFT)
        val right = ChatHeadSnapResolver.resolve(0.0, width, screen, 10, SnapEdge.RIGHT)
        assertEquals(ChatHeadSnapResolver.Snap(-10.0, onRight = false), left)
        assertEquals(ChatHeadSnapResolver.Snap(890.0, onRight = true), right)
    }

    @Test
    fun noneStaysWhereItWasDropped() {
        val snap = ChatHeadSnapResolver.resolve(300.0, width, screen, 0, SnapEdge.NONE)
        assertEquals(ChatHeadSnapResolver.Snap(300.0, onRight = false), snap)
    }

    @Test
    fun positiveMarginKeepsAGapFromTheEdge() {
        val snap = ChatHeadSnapResolver.resolve(900.0, width, screen, -24, SnapEdge.BOTH)
        assertEquals(ChatHeadSnapResolver.Snap(856.0, onRight = true), snap)
    }

    @Test
    fun sideXMatchesTheSnappedEdges() {
        assertEquals(910.0, ChatHeadSnapResolver.sideX(true, width, screen, 30))
        assertEquals(-30.0, ChatHeadSnapResolver.sideX(false, width, screen, 30))
    }

    @Test
    fun snapOffsetHidesPartOfTheBubbleForNegativeMargins() {
        val toPx = { dp: Float -> (dp * 2.5f).toInt() }
        assertEquals(25, ChatHeadSnapResolver.snapOffsetPx(-10f, toPx))
        assertEquals(-20, ChatHeadSnapResolver.snapOffsetPx(8f, toPx))
        assertEquals(0, ChatHeadSnapResolver.snapOffsetPx(0f, toPx))
    }
}
