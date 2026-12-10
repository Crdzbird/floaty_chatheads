package ni.devotion.floaty_chatheads.services

import ni.devotion.floaty_chatheads.session.OverlaySettings
import ni.devotion.floaty_chatheads.session.OverlayTheme
import ni.devotion.floaty_chatheads.utils.EntranceAnimation
import ni.devotion.floaty_chatheads.utils.NotificationVisibility
import ni.devotion.floaty_chatheads.utils.PanelAnchor
import ni.devotion.floaty_chatheads.utils.SnapEdge
import kotlin.test.assertEquals
import kotlin.test.assertNull
import org.junit.jupiter.api.Test

class LegacySettingsReaderTest {
    private val palette = mapOf("primary" to 7)
    private val parse = { json: String -> if (json == "{\"primary\":7}") palette else null }

    private val saved320 = mapOf<String, Any>(
        "has_saved_config" to true,
        "entry_point" to "overlayMain",
        "entry_point_library" to "package:app/overlay.dart",
        "notification_visibility" to "PRIVATE",
        "content_width" to 320,
        "snap_edge" to "LEFT",
        "snap_margin" to 4f,
        "persist_position" to true,
        "entrance_animation" to "POP",
        "panel_anchor" to "ABOVE",
        "debug_mode" to false,
        "auto_launch_on_background" to true,
        "persist_on_app_close" to false,
        "notification_title" to "Chat",
        "badge_color" to 1,
        "badge_text_color" to 2,
        "bubble_border_width" to 1.5f,
        "bubble_shadow_color" to 3,
        "close_tint_color" to 4,
        "overlay_palette" to "{\"primary\":7}",
    )

    @Test
    fun valuesSavedBy320AreRead() {
        val expected = OverlaySettings(
            entryPointLibrary = "package:app/overlay.dart",
            notificationTitle = "Chat",
            notificationVisibility = NotificationVisibility.PRIVATE,
            contentWidth = 320,
            snapEdge = SnapEdge.LEFT,
            snapMargin = 4f,
            persistPosition = true,
            entranceAnimation = EntranceAnimation.POP,
            panelAnchor = PanelAnchor.ABOVE,
            autoLaunchOnBackground = true,
            theme = OverlayTheme(1, 2, null, 1.5f, 3, 4, palette),
        )
        assertEquals(SavedOverlay("overlayMain", expected), LegacySettingsReader.read(saved320, OverlaySettings(), parse))
    }

    @Test
    fun aMissingPaletteKeepsTheCurrentOneAndABadOneClearsIt() {
        val current = OverlaySettings(theme = OverlayTheme(overlayPalette = mapOf("x" to 1)))
        val without = LegacySettingsReader.read(saved320 - "overlay_palette", current, parse)
        assertEquals(mapOf("x" to 1), without?.settings?.theme?.overlayPalette)
        val broken = LegacySettingsReader.read(saved320 + ("overlay_palette" to "oops"), current, parse)
        assertNull(broken?.settings?.theme?.overlayPalette)
    }

    @Test
    fun nothingIsReadWithoutTheSavedFlag() {
        assertNull(LegacySettingsReader.read(saved320 - "has_saved_config", OverlaySettings(), parse))
        assertNull(LegacySettingsReader.read(saved320 - "entry_point", OverlaySettings(), parse))
    }
}
