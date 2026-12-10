import UIKit

/// Moves the overlay window with a single interruptible spring animator.
///
/// A new animation, or a drag, starts from where the window is on screen
/// rather than where the previous animation was heading. With Reduce
/// Motion on, frames change without animation.
@MainActor
final class BubbleMotion {

    private var animator: UIViewPropertyAnimator?

    /// Whether the running animation changes the window size.
    private var animatorResizes = false

    /// Largest relative spring velocity, so a hard fling over a short
    /// distance does not overshoot wildly.
    private static let maxRelativeVelocity: CGFloat = 30

    /// Whether a frame animation is running.
    var isAnimating: Bool { animator?.isRunning == true }

    /// Animates [window] to [target] with a spring seeded by [velocity]
    /// in points per second. [completion] runs when the window arrives,
    /// not when the animation is interrupted.
    func animate(
        _ window: UIWindow,
        to target: CGRect,
        velocity: CGPoint = .zero,
        duration: TimeInterval,
        dampingRatio: CGFloat,
        completion: (@MainActor () -> Void)? = nil
    ) {
        settle(window)
        guard !UIAccessibility.isReduceMotionEnabled else {
            window.frame = target
            completion?()
            return
        }
        let start = window.frame
        let initial = CGVector(
            dx: Self.relative(velocity.x, from: start.minX, to: target.minX),
            dy: Self.relative(velocity.y, from: start.minY, to: target.minY)
        )
        let timing = UISpringTimingParameters(dampingRatio: dampingRatio, initialVelocity: initial)
        let animator = UIViewPropertyAnimator(duration: duration, timingParameters: timing)
        animator.addAnimations { window.frame = target }
        animator.addCompletion { [weak self, weak animator] position in
            guard position == .end else { return }
            if let self, self.animator === animator {
                self.animator = nil
            }
            completion?()
        }
        self.animator = animator
        animatorResizes = start.size != target.size
        animator.startAnimation()
    }

    /// Prepares [window] for a drag. A running move stops where the window
    /// is on screen; a running resize jumps to its end, so the collapsed
    /// bubble never keeps a mid-animation size.
    func interruptForDrag(_ window: UIWindow) {
        guard let running = animator, running.state == .active else {
            animator = nil
            return
        }
        guard animatorResizes else {
            settle(window)
            return
        }
        animator = nil
        running.stopAnimation(false)
        running.finishAnimation(at: .end)
    }

    /// Stops a running animation and leaves [window] at its on-screen
    /// frame.
    func settle(_ window: UIWindow) {
        guard let running = animator else { return }
        animator = nil
        guard running.state == .active else { return }
        let visible = window.layer.presentation()?.frame
        running.stopAnimation(true)
        if let visible {
            window.frame = visible
        }
    }

    /// Stops a running animation without moving the window, for teardown.
    func cancel() {
        guard let running = animator else { return }
        animator = nil
        guard running.state == .active else { return }
        running.stopAnimation(true)
    }

    /// Spring velocity relative to the distance left to travel, as
    /// `UISpringTimingParameters` expects.
    static func relative(_ velocity: CGFloat, from start: CGFloat, to end: CGFloat) -> CGFloat {
        let distance = end - start
        guard abs(distance) >= 1, velocity.isFinite else { return 0 }
        let value = velocity / distance
        return min(max(value, -maxRelativeVelocity), maxRelativeVelocity)
    }

    /// Distance a fling at [velocity] points per second would coast with
    /// normal scroll deceleration.
    static func projectedDistance(_ velocity: CGFloat) -> CGFloat {
        let rate = UIScrollView.DecelerationRate.normal.rawValue
        return velocity / 1000 * rate / (1 - rate)
    }
}
