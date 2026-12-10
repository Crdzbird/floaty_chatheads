package ni.devotion.floaty_chatheads.floating_chathead

import ni.devotion.floaty_chatheads.utils.PanelAnchor
import kotlin.test.assertEquals
import org.junit.jupiter.api.Test

class ExpandedLayoutTest {
    private val metrics = ExpandedLayout.Metrics(headSize = 168, marginTop = 10f, rowPadding = 10, bottomGap = 65)

    @Test
    fun theRowIsRightAligned() {
        assertEquals(888.0, ExpandedLayout.rowX(2, 3, 192, 1080, metrics))
        assertEquals(686.0, ExpandedLayout.rowX(1, 3, 192, 1080, metrics))
        assertEquals(484.0, ExpandedLayout.rowX(0, 3, 192, 1080, metrics))
    }

    @Test
    fun theRowSitsAtTheTopOrAboveTheBottomGap() {
        assertEquals(10.0, ExpandedLayout.rowY(PanelAnchor.BELOW, 2000, metrics))
        assertEquals(1767.0, ExpandedLayout.rowY(PanelAnchor.ABOVE, 2000, metrics))
    }

    @Test
    fun autoPicksBelowOnlyWhenThePanelFits() {
        assertEquals(PanelAnchor.BELOW, ExpandedLayout.resolveAnchor(PanelAnchor.AUTO, 1812, 2000, metrics))
        assertEquals(PanelAnchor.ABOVE, ExpandedLayout.resolveAnchor(PanelAnchor.AUTO, 1813, 2000, metrics))
        assertEquals(PanelAnchor.ABOVE, ExpandedLayout.resolveAnchor(PanelAnchor.ABOVE, 10, 2000, metrics))
    }

    @Test
    fun thePanelOpensBelowTheBubbleAndScalesFromIt() {
        val frame = ExpandedLayout.panelFrame(888f, 10f, 192, 198, 800, 1000, 1080, 2000, PanelAnchor.BELOW, 10f)
        assertEquals(ExpandedLayout.PanelFrame(280f, 218f, 704f, 0f), frame)
    }

    @Test
    fun thePanelIsKeptInsideTheOverlay() {
        val frame = ExpandedLayout.panelFrame(100f, 1767f, 192, 198, 1200, 2500, 1080, 2000, PanelAnchor.ABOVE, 10f)
        assertEquals(ExpandedLayout.PanelFrame(0f, 0f, 196f, 2500f), frame)
    }
}
