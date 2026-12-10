@preconcurrency import Flutter
import Foundation

/// Holds overlay engines that run without a window and shuts closing
/// engines down.
///
/// At most one spare engine is kept: one started ahead of time by
/// `prewarmEngine`, or one kept alive after a close for
/// `keepEngineWarmMs`. Taking the spare for another entry point destroys
/// it. An engine is never destroyed before `releaseDelay` has passed since
/// its close, so the overlay always gets to handle `onChatHeadClosed`.
@MainActor
final class OverlayEngineCache {

    private var spare: FlutterEngine?
    private var spareKey: String?

    /// Uptime before which the spare must not be destroyed, so a close
    /// event sent to it is delivered first.
    private var spareReleaseAt: TimeInterval = 0

    /// Bumped whenever the spare changes, so a stale expiry does nothing.
    private var spareGeneration = 0

    private var retiring: [Int: FlutterEngine] = [:]
    private var nextToken = 0

    /// Shortest time between sending `onChatHeadClosed` to an engine and
    /// destroying it.
    let releaseDelay: TimeInterval

    /// Called after an engine is destroyed.
    var onDestroyed: () -> Void = {}

    init(releaseDelay: TimeInterval) {
        self.releaseDelay = releaseDelay
    }

    /// Entry key of the spare engine, if one is held.
    var heldKey: String? { spare == nil ? nil : spareKey }

    /// Whether an engine waits to be destroyed.
    var retiringCount: Int { retiring.count }

    private static var uptime: TimeInterval { ProcessInfo.processInfo.systemUptime }

    /// Keeps the spare for [key] until it is taken, cancelling any expiry.
    /// Returns `false` when no spare for [key] is held.
    func keepIndefinitely(key: String) -> Bool {
        guard spare != nil, spareKey == key else { return false }
        spareGeneration += 1
        return true
    }

    /// Returns the spare engine when it was started for [key] and stops
    /// holding it. A spare for any other key is destroyed.
    func take(key: String) -> FlutterEngine? {
        guard let engine = spare, spareKey == key else {
            discardSpare()
            return nil
        }
        clearSpare()
        return engine
    }

    /// Holds [engine] as the spare for [key], replacing the current spare.
    /// With [keepFor] the engine is destroyed once that time passes;
    /// [justClosed] keeps it alive at least `releaseDelay`.
    func hold(_ engine: FlutterEngine, key: String, keepFor: TimeInterval?, justClosed: Bool) {
        discardSpare()
        spare = engine
        spareKey = key
        spareReleaseAt = justClosed ? Self.uptime + releaseDelay : 0
        spareGeneration += 1
        guard let keepFor else { return }
        let generation = spareGeneration
        DispatchQueue.main.asyncAfter(deadline: .now() + keepFor) { [weak self] in
            MainActor.assumeIsolated {
                guard let self, self.spareGeneration == generation else { return }
                self.discardSpare()
            }
        }
    }

    /// Destroys the spare engine, waiting out its release delay first.
    func discardSpare() {
        guard let engine = spare else { return }
        let wait = max(0, spareReleaseAt - Self.uptime)
        clearSpare()
        _ = retire(engine, after: wait)
    }

    /// Destroys [engine] after [delay], or earlier through [finish].
    /// Returns the token to pass to [finish].
    func retire(_ engine: FlutterEngine, after delay: TimeInterval) -> Int {
        let token = nextToken
        nextToken += 1
        retiring[token] = engine
        guard delay > 0 else {
            finish(token)
            return token
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
            MainActor.assumeIsolated {
                self?.finish(token)
            }
        }
        return token
    }

    /// Destroys a retiring engine. Safe to call more than once.
    func finish(_ token: Int) {
        guard let engine = retiring.removeValue(forKey: token) else { return }
        engine.destroyContext()
        onDestroyed()
    }

    private func clearSpare() {
        spare = nil
        spareKey = nil
        spareReleaseAt = 0
        spareGeneration += 1
    }
}
