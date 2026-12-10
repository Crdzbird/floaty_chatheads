import UIKit

/// Watches the window scene the overlay lives in.
///
/// On iOS 16 and later it reports geometry changes (rotation, Split View
/// and Stage Manager resizes) through the scene's key-value observable
/// `effectiveGeometry`. On every version it reports the scene
/// disconnecting.
@MainActor
final class SceneObserver {

    private var geometryObservation: NSKeyValueObservation?
    private var disconnectToken: NSObjectProtocol?

    /// Starts watching [scene], replacing any previous one.
    /// [onWillChange] runs just before a geometry change, while window
    /// frames are still in the old coordinate space. [onGeometry] runs on
    /// the next main run loop turn after it, once the windows have their
    /// new safe area insets.
    func start(
        _ scene: UIWindowScene,
        onWillChange: @escaping @MainActor () -> Void,
        onGeometry: @escaping @MainActor () -> Void,
        onDisconnect: @escaping @MainActor () -> Void
    ) {
        stop()
        if #available(iOS 16.0, *) {
            geometryObservation = scene.observe(\.effectiveGeometry, options: [.prior]) { _, change in
                guard !change.isPrior else {
                    MainActor.assumeIsolated { onWillChange() }
                    return
                }
                DispatchQueue.main.async {
                    MainActor.assumeIsolated { onGeometry() }
                }
            }
        }
        disconnectToken = NotificationCenter.default.addObserver(
            forName: UIScene.didDisconnectNotification,
            object: scene,
            queue: .main
        ) { _ in
            MainActor.assumeIsolated { onDisconnect() }
        }
    }

    /// Stops watching.
    func stop() {
        geometryObservation?.invalidate()
        geometryObservation = nil
        if let token = disconnectToken {
            NotificationCenter.default.removeObserver(token)
        }
        disconnectToken = nil
    }
}
