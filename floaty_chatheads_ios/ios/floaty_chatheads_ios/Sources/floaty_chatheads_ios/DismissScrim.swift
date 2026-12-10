import UIKit

/// Clear full-screen window placed just under the expanded panel. A tap
/// outside the panel lands here and collapses it, as on Android.
@MainActor
final class DismissScrim: NSObject {

    private var window: UIWindow?
    private var onTap: (() -> Void)?

    /// True while the scrim is on screen.
    var isShown: Bool { window != nil }

    /// Shows the scrim under [overlay], calling [onTap] for a tap on it.
    func show(below overlay: UIWindow, onTap: @escaping () -> Void) {
        hide()
        let scrim: UIWindow
        if let scene = overlay.windowScene {
            scrim = UIWindow(windowScene: scene)
        } else {
            scrim = UIWindow(frame: overlay.screen.bounds)
        }
        scrim.frame = scrim.screen.bounds
        scrim.windowLevel = UIWindow.Level(rawValue: overlay.windowLevel.rawValue - 1)
        scrim.backgroundColor = .clear
        scrim.rootViewController = UIViewController()
        scrim.rootViewController?.view.backgroundColor = .clear
        scrim.isAccessibilityElement = false
        let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap))
        scrim.addGestureRecognizer(tap)
        scrim.isHidden = false
        window = scrim
        self.onTap = onTap
    }

    /// Removes the scrim.
    func hide() {
        window?.isHidden = true
        window?.rootViewController = nil
        window = nil
        onTap = nil
    }

    @objc private func handleTap() {
        onTap?()
    }
}
