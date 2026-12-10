import UIKit

/// Overlay window that keeps its layer's `shadowPath` in step with its
/// bounds, so a themed shadow is drawn from the path instead of an
/// offscreen pass over the Flutter content.
///
/// A square window (the collapsed bubble) casts a round shadow; any other
/// size casts a rounded rectangle with the layer's corner radius. When the
/// bounds change inside an animation the path follows with the same
/// timing.
final class BubbleWindow: UIWindow {

    override func layoutSubviews() {
        super.layoutSubviews()
        updateShadowPath()
    }

    /// Shadow path for [bounds]. Both shapes are rounded rectangles, so a
    /// resize between them interpolates smoothly.
    static func shadowPath(for bounds: CGRect, cornerRadius: CGFloat) -> CGPath {
        let limit = max(0, min(bounds.width, bounds.height) / 2)
        let isRound = abs(bounds.width - bounds.height) < 0.5
        let radius = isRound ? limit : min(max(cornerRadius, 0), limit)
        return CGPath(
            roundedRect: bounds,
            cornerWidth: radius,
            cornerHeight: radius,
            transform: nil
        )
    }

    /// Sets the shadow path for the current bounds when a shadow is shown.
    func updateShadowPath() {
        guard layer.shadowOpacity > 0 else { return }
        let path = Self.shadowPath(for: bounds, cornerRadius: layer.cornerRadius)
        if let current = layer.shadowPath, current == path { return }
        let from = layer.presentation()?.shadowPath ?? layer.shadowPath
        layer.shadowPath = path
        guard let from, let follow = boundsAnimationCopy() else { return }
        follow.fromValue = from
        follow.toValue = path
        layer.add(follow, forKey: "shadowPath")
    }

    /// A `shadowPath` animation with the timing of the running bounds
    /// animation, or `nil` when the bounds are not animating.
    private func boundsAnimationCopy() -> CABasicAnimation? {
        let keys = layer.animationKeys() ?? []
        guard let key = keys.last(where: { $0.hasPrefix("bounds") }),
              let source = layer.animation(forKey: key) as? CABasicAnimation else { return nil }
        let copy: CABasicAnimation
        if let spring = source as? CASpringAnimation {
            let follow = CASpringAnimation(keyPath: "shadowPath")
            follow.mass = spring.mass
            follow.stiffness = spring.stiffness
            follow.damping = spring.damping
            follow.initialVelocity = spring.initialVelocity
            copy = follow
        } else {
            copy = CABasicAnimation(keyPath: "shadowPath")
        }
        copy.beginTime = source.beginTime
        copy.duration = source.duration
        copy.speed = source.speed
        copy.timeOffset = source.timeOffset
        copy.timingFunction = source.timingFunction
        copy.fillMode = source.fillMode
        return copy
    }
}
