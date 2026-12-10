import UIKit

/// Owns the small numeric badge rendered at the top-right of the
/// chathead window. Lives in its own file so badge sizing / theming
/// is decoupled from window lifecycle. The pill is the label layer's
/// rounded background color, so no `masksToBounds` clip (and no
/// offscreen pass) is needed.
@MainActor
final class BadgeView {

    private weak var hostWindow: UIWindow?
    private var label: UILabel?

    /// Theme-resolved colors. Re-applied on each [install]. Defaults
    /// match the legacy hard-coded look (red bg, white text).
    var backgroundColor: UIColor = .red
    var textColor: UIColor = .white

    /// Current count. `0` hides the badge. Kept across [install] and
    /// [remove] so a count set before the window exists is not lost.
    private(set) var count: Int = 0

    /// Takes the badge colors of [theme], or the defaults for colors it
    /// does not set. Applied on the next [install].
    func applyTheme(_ theme: ChatHeadThemeMessage?) {
        backgroundColor = theme?.badgeColor.map { UIColor(argb: $0) } ?? .red
        textColor = theme?.badgeTextColor.map { UIColor(argb: $0) } ?? .white
    }

    /// Creates and installs the label on [window] and re-applies the
    /// current count. Subsequent calls remove the previous label first.
    func install(on window: UIWindow) {
        remove()
        hostWindow = window

        let label = UILabel()
        label.textAlignment = .center
        label.font = UIFontMetrics(forTextStyle: .caption2).scaledFont(
            for: UIFont.systemFont(ofSize: 10, weight: .bold),
            maximumPointSize: 16,
        )
        label.adjustsFontForContentSizeCategory = true
        label.textColor = textColor
        label.backgroundColor = nil
        label.layer.backgroundColor = backgroundColor.cgColor
        label.clipsToBounds = false
        label.isHidden = true
        label.autoresizingMask = [.flexibleLeftMargin, .flexibleBottomMargin]

        let badgeSize: CGFloat = 18
        label.frame = CGRect(
            x: window.frame.width - badgeSize / 2,
            y: -badgeSize / 2,
            width: badgeSize,
            height: badgeSize,
        )
        label.layer.cornerRadius = badgeSize / 2

        window.addSubview(label)
        self.label = label
        setCount(count)
    }

    /// Updates the displayed count, resizing for 2+ digit numbers.
    func setCount(_ value: Int) {
        count = value
        guard let label = label else { return }

        if value <= 0 {
            label.isHidden = true
            hostWindow?.accessibilityValue = nil
            return
        }

        label.isHidden = false
        let displayText = value > 99 ? "99+" : "\(value)"
        label.text = displayText

        let textSize = (displayText as NSString)
            .size(withAttributes: [.font: label.font!])
        let badgeHeight = max(18, ceil(textSize.height) + 4)
        let badgeWidth = max(badgeHeight, textSize.width + 8)
        if let window = hostWindow {
            label.frame = CGRect(
                x: window.frame.width - badgeWidth / 2,
                y: -badgeHeight / 2,
                width: badgeWidth,
                height: badgeHeight,
            )
        }
        label.layer.cornerRadius = badgeHeight / 2

        let format = NSLocalizedString(
            "%d notifications",
            comment: "Accessibility value of the chathead badge",
        )
        hostWindow?.accessibilityValue = String.localizedStringWithFormat(
            format,
            Int32(clamping: value),
        )
    }

    /// Removes the label from its host window. The count is kept.
    func remove() {
        label?.removeFromSuperview()
        label = nil
        hostWindow = nil
    }
}
