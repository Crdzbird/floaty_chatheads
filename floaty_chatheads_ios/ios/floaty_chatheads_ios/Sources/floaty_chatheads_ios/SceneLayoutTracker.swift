import UIKit

/// Follows the scene of the overlay window and reports when the area the
/// overlay may use changes, by a rotation or a Split View or Stage
/// Manager resize, or when the scene goes away.
@MainActor
final class SceneLayoutTracker {

    private let observer = SceneObserver()
    private weak var window: UIWindow?

    /// Bounds the overlay was last laid out in, so a geometry change can
    /// carry the bubble to the same relative spot in the new bounds.
    private var layoutBounds: BubbleBounds?

    /// Overlay frame captured just before a geometry change, in the
    /// coordinate space of [layoutBounds]. UIKit re-expresses window
    /// frames in the new space during a rotation, so the move is worked
    /// out from this frame instead.
    private var frameBeforeChange: CGRect?

    /// Called with the old and new bounds and the window frame in the
    /// old bounds, only when the bounds really changed.
    var onChange: (_ old: BubbleBounds, _ new: BubbleBounds, _ frame: CGRect) -> Void = { _, _, _ in }

    /// Called when the scene disconnects.
    var onDisconnect: () -> Void = {}

    /// Starts following [window], laid out in [bounds].
    func start(_ window: UIWindow, laidOutIn bounds: BubbleBounds) {
        self.window = window
        layoutBounds = bounds
        guard let scene = window.windowScene else { return }
        observer.start(
            scene,
            onWillChange: { [weak self] in self?.captureFrame() },
            onGeometry: { [weak self] in self?.geometryChanged() },
            onDisconnect: { [weak self] in self?.onDisconnect() }
        )
    }

    /// Records that the overlay was just laid out in [bounds].
    func laidOut(in bounds: BubbleBounds) {
        layoutBounds = bounds
    }

    /// Stops following the window.
    func stop() {
        observer.stop()
        layoutBounds = nil
        window = nil
    }

    /// Keeps the first capture until a geometry change uses it.
    private func captureFrame() {
        guard frameBeforeChange == nil, let window else { return }
        frameBeforeChange = window.frame
    }

    private func geometryChanged() {
        let before = frameBeforeChange
        frameBeforeChange = nil
        guard let window, let old = layoutBounds else { return }
        let bounds = HostScene.bounds(for: window)
        guard bounds != old else { return }
        layoutBounds = bounds
        onChange(old, bounds, before ?? window.frame)
    }
}
