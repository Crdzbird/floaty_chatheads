import UIKit

/// Owns the small numeric badge rendered at the top-right of the
/// chathead window. Lives in its own file so badge sizing / theming
/// is decoupled from window lifecycle. The pill is a plain view with a
/// rounded layer background and the label on top of it is transparent,
/// so no `masksToBounds` clip (and no offscreen pass) is needed.
@MainActor
final class BadgeView {

    private weak var hostWindow: UIWindow?
    private var pill: UIView?
    private var label: UILabel?

    /// Theme-resolved colors. Re-applied on each [install]. Defaults
    /// match the legacy hard-coded look (red bg, white text).
    var backgroundColor: UIColor = .red
    var textColor: UIColor = .white

    /// VoiceOver text of the badge. Re-applied on each [setCount].
    private(set) var semantics = BubbleSemantics()

    /// Current count. `0` hides the badge. Kept across [install] and
    /// [remove] so a count set before the window exists is not lost.
    private(set) var count: Int = 0

    /// Takes the badge colors of [theme], or the defaults for colors it
    /// does not set. Applied on the next [install].
    func applyTheme(_ theme: ChatHeadThemeMessage?) {
        backgroundColor = theme?.badgeColor.map { UIColor(argb: $0) } ?? .red
        textColor = theme?.badgeTextColor.map { UIColor(argb: $0) } ?? .white
    }

    /// Takes the badge text of [semantics]. Applied on the next
    /// [install] or [setCount].
    func applySemantics(_ semantics: BubbleSemantics) {
        self.semantics = semantics
    }

    /// Creates and installs the label on [window] and re-applies the
    /// current count. Subsequent calls remove the previous label first.
    func install(on window: UIWindow) {
        remove()
        hostWindow = window

        let pill = UIView()
        pill.layer.backgroundColor = backgroundColor.cgColor
        pill.isUserInteractionEnabled = false
        pill.isHidden = true
        pill.autoresizingMask = [.flexibleLeftMargin, .flexibleBottomMargin]

        let label = UILabel()
        label.textAlignment = .center
        label.font = UIFontMetrics(forTextStyle: .caption2).scaledFont(
            for: UIFont.systemFont(ofSize: 10, weight: .bold),
            maximumPointSize: 16,
        )
        label.adjustsFontForContentSizeCategory = true
        label.textColor = textColor
        label.backgroundColor = .clear
        label.isOpaque = false
        label.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        pill.addSubview(label)

        layout(pill: pill, label: label, width: 18, height: 18, in: window)

        window.addSubview(pill)
        self.pill = pill
        self.label = label
        setCount(count)
    }

    /// Updates the displayed count, resizing for 2+ digit numbers.
    func setCount(_ value: Int) {
        count = value
        guard let pill = pill, let label = label else { return }

        if value <= 0 {
            pill.isHidden = true
            hostWindow?.accessibilityValue = nil
            return
        }

        pill.isHidden = false
        let displayText = value > 99 ? "99+" : "\(value)"
        label.text = displayText

        let textSize = (displayText as NSString)
            .size(withAttributes: [.font: label.font!])
        let badgeHeight = max(18, ceil(textSize.height) + 4)
        let badgeWidth = max(badgeHeight, textSize.width + 8)
        if let window = hostWindow {
            layout(
                pill: pill, label: label,
                width: badgeWidth, height: badgeHeight, in: window,
            )
        }

        hostWindow?.accessibilityValue = semantics.badge(count: value)
    }

    /// Removes the label from its host window. The count is kept.
    func remove() {
        pill?.removeFromSuperview()
        pill = nil
        label = nil
        hostWindow = nil
    }

    private func layout(
        pill: UIView,
        label: UILabel,
        width: CGFloat,
        height: CGFloat,
        in window: UIWindow,
    ) {
        pill.frame = CGRect(
            x: window.frame.width - width / 2,
            y: -height / 2,
            width: width,
            height: height,
        )
        pill.layer.cornerRadius = height / 2
        label.frame = pill.bounds
    }
}
