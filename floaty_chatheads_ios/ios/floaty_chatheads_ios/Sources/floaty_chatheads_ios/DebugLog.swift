/// Prints plugin diagnostics while the shown overlay has `debugMode` on.
@MainActor
final class DebugLog {

    /// Whether messages are printed.
    var isEnabled = false

    func callAsFunction(_ message: String) {
        guard isEnabled else { return }
        print("[floaty_chatheads] \(message)")
    }
}
