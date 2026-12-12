@preconcurrency import Flutter
import UIKit

/// Flutter view controller of the overlay. While the panel is expanded,
/// VoiceOver's escape gesture pops the overlay's route or, when there is
/// none, collapses the panel.
final class OverlayViewController: FlutterViewController {

    /// Whether the panel is expanded; escape is left to Flutter otherwise.
    var isExpanded: @MainActor () -> Bool = { false }

    /// Collapses the panel.
    var collapse: @MainActor () -> Void = {}

    override func accessibilityPerformEscape() -> Bool {
        guard isExpanded() else {
            return super.accessibilityPerformEscape()
        }
        let channel = engine.navigationChannel
        let collapse = self.collapse
        OverlayEscape.handle(
            popRoute: { reply in channel.invokeMethod("popRoute", arguments: nil, result: reply) },
            collapse: collapse
        )
        return true
    }
}
