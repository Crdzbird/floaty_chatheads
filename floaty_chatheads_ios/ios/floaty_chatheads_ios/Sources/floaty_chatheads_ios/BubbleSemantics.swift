import Foundation

/// VoiceOver text of the chathead: the app's text from a
/// [ChatHeadSemanticsMessage], or the built-in text for every field it
/// leaves unset.
struct BubbleSemantics: Equatable, Sendable {

    /// Placeholder in [badgeTemplate] that stands for the badge count.
    static let countPlaceholder = "{count}"

    let label: String
    let hint: String?
    let badgeTemplate: String?
    let expandAction: String
    let collapseAction: String
    let closeAction: String
    let expandedAnnouncement: String?
    let collapsedAnnouncement: String?

    init(_ message: ChatHeadSemanticsMessage? = nil) {
        label = message?.label ?? NSLocalizedString(
            "Chat bubble",
            comment: "Accessibility label of the collapsed chathead bubble",
        )
        hint = message?.hint
        badgeTemplate = message?.badge
        expandAction = message?.expandAction ?? NSLocalizedString(
            "Expand chat",
            comment: "Accessibility action that expands the chathead",
        )
        collapseAction = message?.collapseAction ?? NSLocalizedString(
            "Collapse chat",
            comment: "Accessibility action that collapses the chathead",
        )
        closeAction = message?.closeAction ?? NSLocalizedString(
            "Close chat bubble",
            comment: "Accessibility action that closes the chathead",
        )
        expandedAnnouncement = message?.expandedAnnouncement
        collapsedAnnouncement = message?.collapsedAnnouncement
    }

    /// Text read for a badge showing [count].
    func badge(count: Int) -> String {
        guard let badgeTemplate else {
            let format = NSLocalizedString(
                "%d notifications",
                comment: "Accessibility value of the chathead badge",
            )
            return String.localizedStringWithFormat(format, Int32(clamping: count))
        }
        return badgeTemplate.replacingOccurrences(of: Self.countPlaceholder, with: String(count))
    }

    /// Name of the action that expands the bubble, or collapses it when
    /// [expanded].
    func toggleAction(expanded: Bool) -> String {
        return expanded ? collapseAction : expandAction
    }

    /// Text announced after the panel expands, or collapses when not
    /// [expanded]. `nil` when the app set none.
    func announcement(expanded: Bool) -> String? {
        return expanded ? expandedAnnouncement : collapsedAnnouncement
    }
}
