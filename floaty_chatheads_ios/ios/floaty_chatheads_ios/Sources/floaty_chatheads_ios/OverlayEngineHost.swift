@preconcurrency import Flutter
import Foundation

/// Owns the engine behind the shown overlay. Starts it, reuses one that
/// was prewarmed or kept warm, connects it to the messenger bridge, and
/// shuts it down or keeps it warm after a close.
@MainActor
final class OverlayEngineHost {

    /// Shortest time between telling an overlay it closed and destroying
    /// its engine.
    static let closeTimeout: TimeInterval = 0.5

    /// Set while the host app's plugins are registered on an overlay
    /// engine, so that registration does not create a second plugin.
    private(set) static var isRegisteringAppPlugins = false

    private let cache = OverlayEngineCache(releaseDelay: OverlayEngineHost.closeTimeout)
    private let bridge: MessengerBridge
    private let log: DebugLog

    private var engine: FlutterEngine?

    /// Entry point the running engine was started with. A re-show with
    /// the same key reuses the engine instead of cold-starting one.
    private var entryKey: String?

    /// How long the engine stays alive after a close, from the last
    /// `keepEngineWarmMs`. Zero destroys it on close.
    private var keepWarmInterval: TimeInterval = 0

    /// Overlay callbacks of the attached engine.
    private(set) var flutterApi: FloatyOverlayFlutterApi?

    /// Called for every new engine once the app's plugins are registered.
    var onEngineStarted: (FlutterEngine) -> Void = { _ in }

    init(bridge: MessengerBridge, log: DebugLog) {
        self.bridge = bridge
        self.log = log
        cache.onDestroyed = { [weak log] in log?("overlay engine destroyed") }
    }

    /// Key identifying an overlay entry point, so engines can be reused.
    static func entryKey(entryPoint: String, library: String?) -> String {
        return "\(library ?? "")#\(entryPoint)"
    }

    /// Whether [candidate] backs the overlay that is showing.
    func isActive(_ candidate: FlutterEngine) -> Bool {
        return engine === candidate
    }

    /// Starts an engine for the entry point and holds it until a show
    /// takes it. Does nothing when one is already running, shown or held.
    /// Returns `false` when the entry point cannot be run.
    func prewarm(entryPoint: String, library: String?) -> Bool {
        let key = Self.entryKey(entryPoint: entryPoint, library: library)
        if engine != nil, entryKey == key { return true }
        if cache.keepIndefinitely(key: key) { return true }
        guard let started = start(entryPoint: entryPoint, library: library) else { return false }
        cache.hold(started, key: key, keepFor: nil, justClosed: false)
        log("prewarm entryPoint=\(entryPoint)")
        return true
    }

    /// Engine for [config], reusing the running or a held one for the
    /// same entry point, attached to the bridge. Returns `nil` when the
    /// entry point cannot be run.
    func acquire(for config: ChatHeadConfig) -> FlutterEngine? {
        let key = Self.entryKey(entryPoint: config.entryPoint, library: config.entryPointLibrary)
        if entryKey != key || engine == nil {
            detach()?.destroyContext()
            let held = cache.take(key: key)
            guard let started = held ?? start(entryPoint: config.entryPoint, library: config.entryPointLibrary) else {
                return nil
            }
            log(held == nil ? "engine started" : "reusing warm engine")
            engine = started
            entryKey = key
        }
        guard let engine else { return nil }
        engine.viewController = nil
        keepWarmInterval = max(0, TimeInterval(config.keepEngineWarmMs ?? 0) / 1000)
        flutterApi = FloatyOverlayFlutterApi(binaryMessenger: engine.binaryMessenger)
        bridge.attachOverlay(engine.binaryMessenger, palette: config.theme?.overlayPalette)
        return engine
    }

    /// Tells the overlay [id] it is closing, then destroys its engine once
    /// it answered or after [closeTimeout], or keeps it warm.
    func close(id: String) {
        guard let engine else { return }
        if keepWarmInterval > 0, let key = entryKey {
            cache.hold(engine, key: key, keepFor: keepWarmInterval, justClosed: true)
            flutterApi?.onChatHeadClosed(id: id) { _ in }
            log("keeping engine warm for \(keepWarmInterval)s")
            return
        }
        let token = cache.retire(engine, after: Self.closeTimeout)
        flutterApi?.onChatHeadClosed(id: id) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.cache.finish(token)
            }
        }
    }

    /// Drops every reference to the engine without destroying it,
    /// answering in-flight forwarded messages with `nil`.
    @discardableResult
    func detach() -> FlutterEngine? {
        let current = engine
        bridge.detachOverlay()
        flutterApi = nil
        engine = nil
        entryKey = nil
        return current
    }

    /// Starts a new engine and registers the host app's plugins on it so
    /// the overlay isolate can use them. Returns `nil` when the entry
    /// point cannot be run.
    private func start(entryPoint: String, library: String?) -> FlutterEngine? {
        let engine = FlutterEngine(name: "floaty_chatheads_overlay")
        guard engine.run(withEntrypoint: entryPoint, libraryURI: library) else {
            engine.destroyContext()
            return nil
        }
        registerAppPlugins(on: engine)
        onEngineStarted(engine)
        return engine
    }

    private func registerAppPlugins(on engine: FlutterEngine) {
        let selector = NSSelectorFromString("registerWithRegistry:")
        guard let registrant = NSClassFromString("GeneratedPluginRegistrant") else { return }
        let registrantClass = registrant as AnyObject
        guard registrantClass.responds(to: selector) else { return }
        Self.isRegisteringAppPlugins = true
        defer { Self.isRegisteringAppPlugins = false }
        _ = registrantClass.perform(selector, with: engine)
    }
}
