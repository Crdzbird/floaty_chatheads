import UIKit

/// Drag and tap recognizers of the collapsed bubble. Both only run while
/// [isEnabled] answers `true`, so the expanded panel receives every touch.
@MainActor
final class BubbleGestures: NSObject, UIGestureRecognizerDelegate {

    var isEnabled: () -> Bool = { true }
    var onPan: (UIPanGestureRecognizer) -> Void = { _ in }
    var onTap: () -> Void = {}

    /// Adds the tap recognizer to [window], and the drag one when [drag].
    func install(on window: UIWindow, drag: Bool) {
        if drag {
            let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
            pan.delegate = self
            window.addGestureRecognizer(pan)
        }
        let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
        tap.cancelsTouchesInView = false
        tap.delaysTouchesEnded = false
        tap.delegate = self
        window.addGestureRecognizer(tap)
    }

    /// Handles the drag gesture. It is `nonisolated` so the ObjC gesture
    /// dispatch calls it synchronously, avoiding a MainActor executor hop
    /// that would cause visible lag during drag.
    @objc nonisolated private func handlePan(_ gesture: UIPanGestureRecognizer) {
        MainActor.assumeIsolated {
            self.onPan(gesture)
        }
    }

    @objc private func handleTap(_ gesture: UITapGestureRecognizer) {
        guard gesture.state == .ended else { return }
        onTap()
    }

    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        return isEnabled()
    }

    func gestureRecognizer(
        _ gestureRecognizer: UIGestureRecognizer,
        shouldReceive touch: UITouch
    ) -> Bool {
        return isEnabled()
    }

    /// Lets the bubble's tap fire together with system tap recognizers on
    /// the window, such as the double-tap interaction, which would
    /// otherwise win the touch and swallow the tap.
    func gestureRecognizer(
        _ gestureRecognizer: UIGestureRecognizer,
        shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer
    ) -> Bool {
        return gestureRecognizer is UITapGestureRecognizer
    }
}
