package ni.devotion.floaty_chatheads.services

import ni.devotion.floaty_chatheads.session.OverlaySemantics
import ni.devotion.floaty_chatheads.session.OverlaySettings
import ni.devotion.floaty_chatheads.session.OverlayTheme
import ni.devotion.floaty_chatheads.utils.EntranceAnimation
import ni.devotion.floaty_chatheads.utils.NotificationVisibility
import ni.devotion.floaty_chatheads.utils.PanelAnchor
import ni.devotion.floaty_chatheads.utils.SnapEdge
import kotlin.test.assertEquals
import kotlin.test.assertNull
import org.junit.jupiter.api.Test

class SettingsCodecTest {
    private val custom = OverlaySettings(
        entryPointLibrary = "package:app/overlay.dart",
        notificationTitle = "Chat",
        notificationDescription = "Running",
        notificationVisibility = NotificationVisibility.SECRET,
        contentWidth = 300,
        contentHeight = -2,
        snapEdge = SnapEdge.RIGHT,
        snapMargin = 2.3f,
        persistPosition = true,
        entranceAnimation = EntranceAnimation.FADE,
        panelAnchor = PanelAnchor.AUTO,
        theme = OverlayTheme(1, 2, 3, 1.5f, 4, 5, mapOf("primary" to -16776961)),
        autoLaunchOnBackground = true,
        persistOnAppClose = true,
        stayReadyInForeground = true,
        debugMode = true,
        semantics = OverlaySemantics(label = "Support chat", badge = "{count} unread"),
    )

    @Test
    fun settingsSurviveARoundTrip() {
        val saved = SavedOverlay("overlayMain", custom)
        assertEquals(saved, SettingsCodec.decode(SettingsCodec.encode(saved), OverlaySettings()))
    }

    @Test
    fun jsonNumberTypesAreAccepted() {
        val map = SettingsCodec.encode(SavedOverlay("overlayMain", custom)).toMutableMap()
        map["snapMargin"] = 2.3
        map["contentWidth"] = 300L
        map["overlayPalette"] = mapOf("primary" to -16776961L)
        assertEquals(custom, SettingsCodec.decode(map, OverlaySettings())?.settings)
    }

    @Test
    fun unsavedValuesComeFromTheCurrentSettings() {
        val current = OverlaySettings(keepEngineWarmMs = 5000, theme = OverlayTheme(overlayPalette = mapOf("a" to 1)))
        val saved = SavedOverlay("overlayMain", OverlaySettings())
        val decoded = SettingsCodec.decode(SettingsCodec.encode(saved), current)?.settings
        assertEquals(5000L, decoded?.keepEngineWarmMs)
        assertEquals(mapOf("a" to 1), decoded?.theme?.overlayPalette)
    }

    @Test
    fun unknownValuesFallBackToDefaults() {
        val decoded = SettingsCodec.decode(mapOf("entryPoint" to "main", "snapEdge" to "TOP"), OverlaySettings())
        assertEquals(SavedOverlay("main", OverlaySettings()), decoded)
    }

    @Test
    fun dataSavedWithoutSemanticsLoadsTheBuiltInText() {
        val old = SettingsCodec.encode(SavedOverlay("overlayMain", custom)) - "semantics"
        val decoded = SettingsCodec.decode(old, OverlaySettings(semantics = OverlaySemantics(panel = "Live")))
        assertEquals(custom.copy(semantics = OverlaySemantics()), decoded?.settings)
    }

    @Test
    fun nothingIsRestoredWithoutAnEntryPoint() {
        assertNull(SettingsCodec.decode(mapOf("snapEdge" to "LEFT"), OverlaySettings()))
    }
}
