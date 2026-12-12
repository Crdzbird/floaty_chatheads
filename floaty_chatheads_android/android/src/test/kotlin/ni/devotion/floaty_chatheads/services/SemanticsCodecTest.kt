package ni.devotion.floaty_chatheads.services

import ni.devotion.floaty_chatheads.session.OverlaySemantics
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import org.junit.jupiter.api.Test

class SemanticsCodecTest {
    private val custom = OverlaySemantics(
        label = "Support chat",
        hint = "Double tap to open",
        badge = "{count} unread",
        expandAction = "Open",
        collapseAction = "Shut",
        closeAction = "Dismiss",
        closeTarget = "Drop zone",
        panel = "Messages",
        expandedAnnouncement = "Opened",
        collapsedAnnouncement = "Closed",
        dragAnnouncement = "Moving",
        closeTargetAnnouncement = "Drop zone shown",
        panelHiddenAnnouncement = "Messages hidden",
    )

    @Test
    fun semanticsSurviveARoundTrip() {
        assertEquals(custom, SemanticsCodec.decode(SemanticsCodec.encode(custom)))
        assertEquals(OverlaySemantics(), SemanticsCodec.decode(SemanticsCodec.encode(OverlaySemantics())))
    }

    @Test
    fun nullLabelAndHintAreNotSaved() {
        val map = SemanticsCodec.encode(OverlaySemantics())
        assertFalse("label" in map)
        assertFalse("hint" in map)
        assertEquals(11, map.size)
    }

    @Test
    fun missingOrInvalidValuesReadAsTheBuiltInText() {
        assertEquals(OverlaySemantics(), SemanticsCodec.decode(null))
        assertEquals(OverlaySemantics(), SemanticsCodec.decode("text"))
        assertEquals(OverlaySemantics(panel = "Messages"), SemanticsCodec.decode(mapOf("panel" to "Messages", "badge" to 3)))
    }
}
