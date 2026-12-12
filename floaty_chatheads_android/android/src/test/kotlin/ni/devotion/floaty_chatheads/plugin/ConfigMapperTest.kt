package ni.devotion.floaty_chatheads.plugin

import ni.devotion.floaty_chatheads.generated.ChatHeadConfig
import ni.devotion.floaty_chatheads.generated.ChatHeadSemanticsMessage
import ni.devotion.floaty_chatheads.generated.ChatHeadThemeMessage
import ni.devotion.floaty_chatheads.generated.EntranceAnimationMessage
import ni.devotion.floaty_chatheads.generated.NotificationVisibilityMessage
import ni.devotion.floaty_chatheads.generated.OverlayFlagMessage
import ni.devotion.floaty_chatheads.generated.PanelAnchorMessage
import ni.devotion.floaty_chatheads.generated.SnapEdgeMessage
import ni.devotion.floaty_chatheads.session.OverlaySemantics
import ni.devotion.floaty_chatheads.session.OverlaySettings
import ni.devotion.floaty_chatheads.session.OverlayTheme
import ni.devotion.floaty_chatheads.utils.EntranceAnimation
import ni.devotion.floaty_chatheads.utils.NotificationVisibility
import ni.devotion.floaty_chatheads.utils.PanelAnchor
import ni.devotion.floaty_chatheads.utils.SnapEdge
import kotlin.test.assertEquals
import org.junit.jupiter.api.Test

class ConfigMapperTest {
    private fun config(theme: ChatHeadThemeMessage? = null, title: String? = null) = ChatHeadConfig(
        entryPoint = "overlayMain",
        entryPointLibrary = "package:app/overlay.dart",
        contentWidth = 300,
        contentHeight = -2,
        notificationTitle = title,
        flag = OverlayFlagMessage.values().first(),
        enableDrag = true,
        notificationVisibility = NotificationVisibilityMessage.VISIBILITY_SECRET,
        snapEdge = SnapEdgeMessage.NONE,
        snapMargin = 6.0,
        persistPosition = true,
        entranceAnimation = EntranceAnimationMessage.SLIDE_FROM_EDGE,
        panelAnchor = PanelAnchorMessage.AUTO,
        theme = theme,
        debugMode = true,
        autoLaunchOnBackground = true,
        persistOnAppClose = true,
        keepEngineWarmMs = 3000,
        stayReadyInForeground = true,
    )

    @Test
    fun everyFieldIsMapped() {
        val expected = OverlaySettings(
            entryPointLibrary = "package:app/overlay.dart",
            notificationVisibility = NotificationVisibility.SECRET,
            contentWidth = 300,
            contentHeight = -2,
            snapEdge = SnapEdge.NONE,
            snapMargin = 6f,
            persistPosition = true,
            entranceAnimation = EntranceAnimation.SLIDE_FROM_EDGE,
            panelAnchor = PanelAnchor.AUTO,
            autoLaunchOnBackground = true,
            persistOnAppClose = true,
            stayReadyInForeground = true,
            debugMode = true,
            keepEngineWarmMs = 3000,
        )
        assertEquals(expected, ConfigMapper.toSettings(config(), OverlaySettings()))
    }

    @Test
    fun missingTitleAndThemeValuesKeepThePreviousOnes() {
        val previous = OverlaySettings(notificationTitle = "Old", theme = OverlayTheme(badgeColor = 9, closeTintColor = 8))
        val theme = ChatHeadThemeMessage(badgeTextColor = 0xFF00FF00, overlayPalette = mapOf("p" to 5L, null to 1L, "q" to null))
        val mapped = ConfigMapper.toSettings(config(theme), previous)
        assertEquals("Old", mapped.notificationTitle)
        assertEquals(OverlayTheme(badgeColor = 9, badgeTextColor = 0xFF00FF00.toInt(), closeTintColor = 8, overlayPalette = mapOf("p" to 5)), mapped.theme)
    }

    @Test
    fun semanticsAreMappedAndMissingTextIsBuiltIn() {
        val message = ChatHeadSemanticsMessage(label = "Support chat", hint = "Opens", badge = "{count} unread", panelHiddenAnnouncement = "Gone")
        val mapped = ConfigMapper.toSettings(config().copy(semantics = message), OverlaySettings())
        val expected = OverlaySemantics(label = "Support chat", hint = "Opens", badge = "{count} unread", panelHiddenAnnouncement = "Gone")
        assertEquals(expected, mapped.semantics)
    }

    @Test
    fun everySemanticsFieldIsMapped() {
        val message = ChatHeadSemanticsMessage(
            "l", "h", "b", "ea", "ca", "cl", "ct", "p", "xa", "ka", "da", "ta", "ph",
        )
        val expected = OverlaySemantics("l", "h", "b", "ea", "ca", "cl", "ct", "p", "xa", "ka", "da", "ta", "ph")
        assertEquals(expected, ConfigMapper.toSettings(config().copy(semantics = message), OverlaySettings()).semantics)
    }

    @Test
    fun aShowWithoutSemanticsUsesTheBuiltInText() {
        val previous = OverlaySettings(semantics = OverlaySemantics(label = "Old"))
        assertEquals(OverlaySemantics(), ConfigMapper.toSettings(config(), previous).semantics)
    }

    @Test
    fun aShowWithoutKeepWarmDestroysTheEngineOnClose() {
        val mapped = ConfigMapper.toSettings(config(title = "New").copy(keepEngineWarmMs = null), OverlaySettings(keepEngineWarmMs = 9))
        assertEquals(0L, mapped.keepEngineWarmMs)
        assertEquals("New", mapped.notificationTitle)
    }
}
