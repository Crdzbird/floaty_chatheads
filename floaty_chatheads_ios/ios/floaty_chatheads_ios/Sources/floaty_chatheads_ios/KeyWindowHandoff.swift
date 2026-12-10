import UIKit

/// Moves key focus to the expanded panel so it can take text input, and
/// hands it back to the host app window that held it.
@MainActor
final class KeyWindowHandoff {

    private weak var previousKeyWindow: UIWindow?

    /// Makes [window] key, remembering the window that was key before.
    func take(_ window: UIWindow) {
        guard !window.isKeyWindow else { return }
        previousKeyWindow = window.windowScene?.windows.first { $0.isKeyWindow }
        window.makeKey()
    }

    /// Hands key focus from [window] back to the remembered window, or
    /// to another visible window of its scene.
    func giveBack(from window: UIWindow?) {
        let previous = previousKeyWindow
        previousKeyWindow = nil
        guard let window, window.isKeyWindow else { return }
        window.endEditing(true)
        let target = previous ?? window.windowScene?.windows.first { $0 !== window && !$0.isHidden }
        target?.makeKey()
    }
}
