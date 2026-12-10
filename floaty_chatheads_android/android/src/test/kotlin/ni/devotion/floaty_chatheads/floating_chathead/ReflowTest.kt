package ni.devotion.floaty_chatheads.floating_chathead

import ni.devotion.floaty_chatheads.utils.SnapEdge
import kotlin.test.assertEquals
import org.junit.jupiter.api.Test

class ReflowTest {
    private val portrait = ScreenSize(1080, 2200)
    private val landscape = ScreenSize(2200, 1080)

    @Test
    fun aRightSnappedBubbleStaysOnTheRightAfterRotation() {
        val target = ChatHeadSnapResolver.reflow(1050.0, 1800.0, 168, 168, landscape, 30, SnapEdge.BOTH, true)
        assertEquals(ChatHeadSnapResolver.Snap2D(2062.0, 912.0, true), target)
    }

    @Test
    fun aLeftSnappedBubbleKeepsItsHeightWhenItFits() {
        val target = ChatHeadSnapResolver.reflow(-30.0, 400.0, 168, 168, landscape, 30, SnapEdge.BOTH, false)
        assertEquals(ChatHeadSnapResolver.Snap2D(-30.0, 400.0, false), target)
    }

    @Test
    fun aFreeBubbleIsKeptInsideTheScreen() {
        val target = ChatHeadSnapResolver.reflow(2000.0, -50.0, 168, 168, portrait, 30, SnapEdge.NONE, true)
        assertEquals(ChatHeadSnapResolver.Snap2D(912.0, 0.0, true), target)
    }

    @Test
    fun usableSizeSubtractsInsets() {
        assertEquals(ScreenSize(1080, 2274), ScreenSize.usable(1080, 2400, 0, 0, 0, 126))
        assertEquals(ScreenSize(0, 0), ScreenSize.usable(10, 10, 20, 20, 0, 0))
    }
}
