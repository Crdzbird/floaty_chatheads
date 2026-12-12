package ni.devotion.floaty_chatheads.plugin

import ni.devotion.floaty_chatheads.generated.ChatHeadConfig
import ni.devotion.floaty_chatheads.generated.ChatHeadSemanticsMessage
import ni.devotion.floaty_chatheads.generated.ChatHeadThemeMessage
import ni.devotion.floaty_chatheads.generated.EntranceAnimationMessage
import ni.devotion.floaty_chatheads.generated.NotificationVisibilityMessage
import ni.devotion.floaty_chatheads.generated.PanelAnchorMessage
import ni.devotion.floaty_chatheads.generated.SnapEdgeMessage
import ni.devotion.floaty_chatheads.session.OverlaySemantics
import ni.devotion.floaty_chatheads.session.OverlaySettings
import ni.devotion.floaty_chatheads.session.OverlayTheme
import ni.devotion.floaty_chatheads.utils.EntranceAnimation
import ni.devotion.floaty_chatheads.utils.NotificationVisibility
import ni.devotion.floaty_chatheads.utils.PanelAnchor
import ni.devotion.floaty_chatheads.utils.SnapEdge

/**
 * Pure mapping of the Pigeon [ChatHeadConfig] of a show to the
 * [OverlaySettings] it shows with. A missing notification title and
 * missing theme values keep the previous ones; missing semantics fall
 * back to the built-in text.
 */
internal object ConfigMapper {
    fun toSettings(config: ChatHeadConfig, previous: OverlaySettings): OverlaySettings = previous.copy(
        notificationTitle = config.notificationTitle ?: previous.notificationTitle,
        notificationDescription = config.notificationDescription,
        notificationVisibility = visibility(config.notificationVisibility),
        entryPointLibrary = config.entryPointLibrary,
        contentWidth = config.contentWidth?.toInt(),
        contentHeight = config.contentHeight?.toInt(),
        snapEdge = snapEdge(config.snapEdge),
        snapMargin = config.snapMargin.toFloat(),
        persistPosition = config.persistPosition,
        entranceAnimation = entranceAnimation(config.entranceAnimation),
        panelAnchor = panelAnchor(config.panelAnchor),
        debugMode = config.debugMode,
        keepEngineWarmMs = config.keepEngineWarmMs ?: 0L,
        autoLaunchOnBackground = config.autoLaunchOnBackground,
        persistOnAppClose = config.persistOnAppClose,
        stayReadyInForeground = config.stayReadyInForeground,
        theme = theme(config.theme, previous.theme),
        semantics = semantics(config.semantics),
    )

    private fun semantics(message: ChatHeadSemanticsMessage?): OverlaySemantics {
        val defaults = OverlaySemantics()
        if (message == null) return defaults
        return OverlaySemantics(
            label = message.label,
            hint = message.hint,
            badge = message.badge ?: defaults.badge,
            expandAction = message.expandAction ?: defaults.expandAction,
            collapseAction = message.collapseAction ?: defaults.collapseAction,
            closeAction = message.closeAction ?: defaults.closeAction,
            closeTarget = message.closeTarget ?: defaults.closeTarget,
            panel = message.panel ?: defaults.panel,
            expandedAnnouncement = message.expandedAnnouncement ?: defaults.expandedAnnouncement,
            collapsedAnnouncement = message.collapsedAnnouncement ?: defaults.collapsedAnnouncement,
            dragAnnouncement = message.dragAnnouncement ?: defaults.dragAnnouncement,
            closeTargetAnnouncement = message.closeTargetAnnouncement ?: defaults.closeTargetAnnouncement,
            panelHiddenAnnouncement = message.panelHiddenAnnouncement ?: defaults.panelHiddenAnnouncement,
        )
    }

    private fun theme(message: ChatHeadThemeMessage?, previous: OverlayTheme): OverlayTheme {
        if (message == null) return previous
        return OverlayTheme(
            badgeColor = message.badgeColor?.toInt() ?: previous.badgeColor,
            badgeTextColor = message.badgeTextColor?.toInt() ?: previous.badgeTextColor,
            bubbleBorderColor = message.bubbleBorderColor?.toInt() ?: previous.bubbleBorderColor,
            bubbleBorderWidth = message.bubbleBorderWidth?.toFloat() ?: previous.bubbleBorderWidth,
            bubbleShadowColor = message.bubbleShadowColor?.toInt() ?: previous.bubbleShadowColor,
            closeTintColor = message.closeTintColor?.toInt() ?: previous.closeTintColor,
            overlayPalette = message.overlayPalette?.let(::palette) ?: previous.overlayPalette,
        )
    }

    private fun palette(raw: Map<String?, Long?>): Map<String, Int> =
        raw.entries.mapNotNull { (name, color) ->
            if (name == null || color == null) return@mapNotNull null
            name to color.toInt()
        }.toMap()

    private fun visibility(message: NotificationVisibilityMessage) = when (message) {
        NotificationVisibilityMessage.VISIBILITY_PUBLIC -> NotificationVisibility.PUBLIC
        NotificationVisibilityMessage.VISIBILITY_SECRET -> NotificationVisibility.SECRET
        NotificationVisibilityMessage.VISIBILITY_PRIVATE -> NotificationVisibility.PRIVATE
    }

    private fun snapEdge(message: SnapEdgeMessage) = when (message) {
        SnapEdgeMessage.BOTH -> SnapEdge.BOTH
        SnapEdgeMessage.LEFT -> SnapEdge.LEFT
        SnapEdgeMessage.RIGHT -> SnapEdge.RIGHT
        SnapEdgeMessage.NONE -> SnapEdge.NONE
    }

    private fun entranceAnimation(message: EntranceAnimationMessage) = when (message) {
        EntranceAnimationMessage.NONE -> EntranceAnimation.NONE
        EntranceAnimationMessage.POP -> EntranceAnimation.POP
        EntranceAnimationMessage.SLIDE_FROM_EDGE -> EntranceAnimation.SLIDE_FROM_EDGE
        EntranceAnimationMessage.FADE -> EntranceAnimation.FADE
    }

    private fun panelAnchor(message: PanelAnchorMessage) = when (message) {
        PanelAnchorMessage.BELOW -> PanelAnchor.BELOW
        PanelAnchorMessage.ABOVE -> PanelAnchor.ABOVE
        PanelAnchorMessage.AUTO -> PanelAnchor.AUTO
    }
}
