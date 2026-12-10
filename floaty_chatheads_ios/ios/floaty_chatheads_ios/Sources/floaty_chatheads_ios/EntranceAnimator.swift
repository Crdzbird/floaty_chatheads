import UIKit

/// Plays the configured entrance animation when an overlay window first
/// appears. Lives in its own file so the four animation styles can be
/// read/modified without scrolling past the plugin's lifecycle code.
@MainActor
enum EntranceAnimator {

    /// Gap kept between the screen edge and a sliding window before it
    /// enters, so the badge and shadow start off screen too.
    private static let offscreenGap: CGFloat = 24

    /// Duration of the fade used instead of any motion when Reduce Motion
    /// is on.
    private static let reducedFadeDuration: TimeInterval = 0.15

    /// Plays [animation] on [window]. A slide enters from the screen edge
    /// the bubble sits on and runs through [motion], so a drag that starts
    /// mid-slide picks the bubble up where it is.
    static func apply(
        to window: UIWindow,
        animation: EntranceAnimationMessage,
        screenWidth: CGFloat,
        motion: BubbleMotion,
    ) {
        if animation != .none, UIAccessibility.isReduceMotionEnabled {
            fade(window, duration: reducedFadeDuration)
            return
        }
        switch animation {
        case .none:
            window.alpha = 1
            window.isHidden = false

        case .pop:
            window.transform = CGAffineTransform(scaleX: 0.01, y: 0.01)
            window.alpha = 1
            window.isHidden = false
            UIView.animate(
                withDuration: 0.5,
                delay: 0,
                usingSpringWithDamping: 0.6,
                initialSpringVelocity: 0.8,
                options: [.allowUserInteraction],
                animations: { window.transform = .identity },
                completion: nil,
            )

        case .slideFromEdge:
            let target = window.frame
            var start = target
            start.origin.x = slideStartX(for: target, screenWidth: screenWidth)
            window.frame = start
            window.alpha = 1
            window.isHidden = false
            motion.animate(window, to: target, duration: 0.5, dampingRatio: 0.8)

        case .fade:
            fade(window, duration: 0.25)
        }
    }

    /// Off-screen x a slide starts from: past the left edge when the
    /// window's center is on the left half of the screen, else past the
    /// right edge.
    static func slideStartX(for frame: CGRect, screenWidth: CGFloat) -> CGFloat {
        if frame.midX < screenWidth / 2 {
            return -frame.width - offscreenGap
        }
        return screenWidth + offscreenGap
    }

    private static func fade(_ window: UIWindow, duration: TimeInterval) {
        window.alpha = 0
        window.isHidden = false
        UIView.animate(
            withDuration: duration,
            delay: 0,
            options: [.allowUserInteraction],
            animations: { window.alpha = 1 },
            completion: nil,
        )
    }
}
