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

    /// Exposes the collapsed bubble to assistive technologies as a button
    /// with the label and hint of [semantics].
    func describeAsBubble(_ semantics: BubbleSemantics) {
        isAccessibilityElement = true
        accessibilityLabel = semantics.label
        accessibilityHint = semantics.hint
        accessibilityTraits = .button
    }

    /// Sets the VoiceOver actions of the bubble, named from [semantics]:
    /// [toggle] expands it, or collapses it when [expanded], and [close]
    /// closes it.
    func setBubbleActions(
        _ semantics: BubbleSemantics,
        expanded: Bool,
        toggle: @escaping @MainActor () -> Void,
        close: @escaping @MainActor () -> Void,
    ) {
        accessibilityCustomActions = [
            Self.action(named: semantics.toggleAction(expanded: expanded), perform: toggle),
            Self.action(named: semantics.closeAction, perform: close),
        ]
    }

    private static func action(
        named name: String,
        perform: @escaping @MainActor () -> Void,
    ) -> UIAccessibilityCustomAction {
        return UIAccessibilityCustomAction(name: name) { _ in
            MainActor.assumeIsolated { perform() }
            return true
        }
    }
}
