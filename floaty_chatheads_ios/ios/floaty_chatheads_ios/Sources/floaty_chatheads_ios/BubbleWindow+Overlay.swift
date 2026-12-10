import UIKit

/// Setup of the window that shows the overlay engine.
extension BubbleWindow {

    /// New overlay window in the host app's scene, or a sceneless window
    /// when the app has none.
    static func inHostScene() -> BubbleWindow {
        return HostScene.resolve().map { BubbleWindow(windowScene: $0) } ?? BubbleWindow()
    }

    /// Shows [content] above the host app's windows with the rounded,
    /// optionally themed look of the bubble.
    func present(_ content: UIViewController, theme: ChatHeadThemeMessage?) {
        windowLevel = .alert + 1
        rootViewController = content
        backgroundColor = .clear
        clipsToBounds = false
        layer.cornerRadius = 16
        OverlayThemer.apply(to: self, theme: theme)
        updateShadowPath()
    }

    /// Exposes the collapsed bubble to assistive technologies as a button.
    func describeAsBubble() {
        isAccessibilityElement = true
        accessibilityLabel = NSLocalizedString(
            "Chat bubble",
            comment: "Accessibility label of the collapsed chathead bubble",
        )
        accessibilityTraits = .button
    }
}
