import UIKit

/// Finds the window scene the overlay belongs to and the area it may use.
@MainActor
enum HostScene {

    /// Scene of the host app's key window, else of the app delegate's
    /// window, else the first foreground active window scene, else any
    /// window scene.
    static func resolve() -> UIWindowScene? {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        if let keyed = scenes.first(where: { $0.keyWindow != nil }) {
            return keyed
        }
        if let delegateScene = UIApplication.shared.delegate?.window??.windowScene {
            return delegateScene
        }
        return scenes.first { $0.activationState == .foregroundActive } ?? scenes.first
    }

    /// Full screen host window of [scene] whose safe area the overlay
    /// respects: the key window when it is not an overlay window, else
    /// the first visible window that is not one.
    static func hostWindow(in scene: UIWindowScene) -> UIWindow? {
        if let key = scene.keyWindow, !(key is BubbleWindow) {
            return key
        }
        return scene.windows.first { !($0 is BubbleWindow) && !$0.isHidden }
    }

    /// Allowed bounds for the overlay [window], or for the host scene
    /// when there is no window yet.
    static func bounds(for window: UIWindow?) -> BubbleBounds {
        guard let scene = window?.windowScene ?? resolve() else {
            return BubbleBounds(container: window?.screen.bounds ?? .zero, insets: .zero)
        }
        let insets = hostWindow(in: scene)?.safeAreaInsets ?? .zero
        return BubbleBounds(container: scene.coordinateSpace.bounds, insets: insets)
    }
}
