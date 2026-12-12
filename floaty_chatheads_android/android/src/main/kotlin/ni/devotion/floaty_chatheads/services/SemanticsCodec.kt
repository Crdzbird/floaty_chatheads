package ni.devotion.floaty_chatheads.services

import ni.devotion.floaty_chatheads.session.OverlaySemantics

/**
 * Pure conversion of [OverlaySemantics] to and from a map of strings,
 * saved under one key by [SettingsCodec]. A missing or non-string value
 * reads as the built-in text, so data saved before 4.1.0 still loads.
 */
internal object SemanticsCodec {
    fun encode(semantics: OverlaySemantics): Map<String, String> = listOf(
        "label" to semantics.label,
        "hint" to semantics.hint,
        "badge" to semantics.badge,
        "expandAction" to semantics.expandAction,
        "collapseAction" to semantics.collapseAction,
        "closeAction" to semantics.closeAction,
        "closeTarget" to semantics.closeTarget,
        "panel" to semantics.panel,
        "expandedAnnouncement" to semantics.expandedAnnouncement,
        "collapsedAnnouncement" to semantics.collapsedAnnouncement,
        "dragAnnouncement" to semantics.dragAnnouncement,
        "closeTargetAnnouncement" to semantics.closeTargetAnnouncement,
        "panelHiddenAnnouncement" to semantics.panelHiddenAnnouncement,
    ).mapNotNull { (key, text) -> text?.let { key to it } }.toMap()

    /** Reads [value], the saved map, or the built-in text when it is not a map. */
    fun decode(value: Any?): OverlaySemantics {
        val defaults = OverlaySemantics()
        val map = value as? Map<*, *> ?: return defaults
        fun text(key: String): String? = map[key] as? String
        return OverlaySemantics(
            label = text("label"),
            hint = text("hint"),
            badge = text("badge") ?: defaults.badge,
            expandAction = text("expandAction") ?: defaults.expandAction,
            collapseAction = text("collapseAction") ?: defaults.collapseAction,
            closeAction = text("closeAction") ?: defaults.closeAction,
            closeTarget = text("closeTarget") ?: defaults.closeTarget,
            panel = text("panel") ?: defaults.panel,
            expandedAnnouncement = text("expandedAnnouncement") ?: defaults.expandedAnnouncement,
            collapsedAnnouncement = text("collapsedAnnouncement") ?: defaults.collapsedAnnouncement,
            dragAnnouncement = text("dragAnnouncement") ?: defaults.dragAnnouncement,
            closeTargetAnnouncement = text("closeTargetAnnouncement") ?: defaults.closeTargetAnnouncement,
            panelHiddenAnnouncement = text("panelHiddenAnnouncement") ?: defaults.panelHiddenAnnouncement,
        )
    }
}
