import Foundation

/// What VoiceOver's escape gesture does on the expanded panel: the
/// overlay's navigator pops its top route first, and the panel collapses
/// only when there was nothing to pop, the same as Back on Android.
@MainActor
enum OverlayEscape {

    /// Asks [popRoute] to pop a route and runs [collapse] unless its
    /// reply is `true`. A missing handler or an error collapses too.
    static func handle(
        popRoute: (@escaping (Any?) -> Void) -> Void,
        collapse: @escaping @MainActor () -> Void
    ) {
        popRoute { reply in
            guard (reply as? Bool) != true else { return }
            MainActor.assumeIsolated { collapse() }
        }
    }
}
