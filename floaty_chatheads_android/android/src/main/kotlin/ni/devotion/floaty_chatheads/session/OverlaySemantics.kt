package ni.devotion.floaty_chatheads.session

/**
 * TalkBack text of the overlay. Every field defaults to the built-in
 * English text. A null [label] reads as `Chat bubble <id>` and a null
 * [hint] adds no hint. [badge] holds [COUNT_PLACEHOLDER] where the badge
 * count goes.
 */
internal data class OverlaySemantics(
    val label: String? = null,
    val hint: String? = null,
    val badge: String = DEFAULT_BADGE,
    val expandAction: String = "Expand chat",
    val collapseAction: String = "Collapse chat",
    val closeAction: String = "Close chat bubble",
    val closeTarget: String = "Close target. Drop here to dismiss.",
    val panel: String = "Chat content panel",
    val expandedAnnouncement: String = "Chat expanded",
    val collapsedAnnouncement: String = "Chat collapsed",
    val dragAnnouncement: String = "Dragging chat bubble",
    val closeTargetAnnouncement: String = "Close target visible",
    val panelHiddenAnnouncement: String = "Content panel hidden",
) {
    /** [badge] with [COUNT_PLACEHOLDER] replaced by [count]. */
    fun badgeText(count: Int): String = badge.replace(COUNT_PLACEHOLDER, count.toString())

    /** Label of the bubble [id]: its own [headLabel], else [label], else `Chat bubble <id>`. */
    fun bubbleLabel(id: String, headLabel: String?): String = headLabel ?: label ?: "Chat bubble $id"

    /** Content description of the bubble [id], with the badge text when [badgeCount] is positive. */
    fun bubbleDescription(id: String, headLabel: String?, badgeCount: Int): String {
        val name = bubbleLabel(id, headLabel)
        if (badgeCount <= 0) return name
        return "$name, ${badgeText(badgeCount)}"
    }

    companion object {
        const val COUNT_PLACEHOLDER = "{count}"
        const val DEFAULT_BADGE = "$COUNT_PLACEHOLDER new messages"
    }
}
