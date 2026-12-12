@preconcurrency import Flutter
import UIKit

/// iOS implementation of floaty_chatheads. Answers the Pigeon host APIs
/// and wires the overlay engine host, the messenger bridge and the
/// overlay window controller together.
@MainActor
public final class FloatyChatheadsPlugin: NSObject, FlutterPlugin, @preconcurrency FloatyHostApi, @preconcurrency FloatyOverlayHostApi {

    /// iOS shows a single chathead, always reported with this id.
    private static let chatHeadId = "default"

    private static weak var mainInstance: FloatyChatheadsPlugin?

    private let log = DebugLog()
    private let bridge = MessengerBridge()

    private lazy var engines: OverlayEngineHost = {
        let host = OverlayEngineHost(bridge: bridge, log: log)
        host.onEngineStarted = { [weak self] engine in self?.serveOverlayHostApi(on: engine) }
        return host
    }()

    private lazy var overlay: OverlayWindowController = {
        let controller = OverlayWindowController(store: UserDefaultsPositionStore(defaults: .standard), log: log)
        controller.events = self
        controller.onSceneDisconnect = { [weak self] in self?.close() }
        controller.onClose = { [weak self] in self?.close() }
        return controller
    }()

    /// Registers the plugin. It is `nonisolated` to satisfy FlutterPlugin's
    /// static registration requirement; instance methods are @MainActor-isolated.
    /// On an overlay engine it only serves the main instance's host API.
    nonisolated public static func register(with registrar: FlutterPluginRegistrar) {
        MainActor.assumeIsolated {
            if OverlayEngineHost.isRegisteringAppPlugins {
                if let main = mainInstance {
                    FloatyHostApiSetup.setUp(binaryMessenger: registrar.messenger(), api: main)
                }
                return
            }
            let instance = FloatyChatheadsPlugin()
            mainInstance = instance
            FloatyHostApiSetup.setUp(binaryMessenger: registrar.messenger(), api: instance)
            instance.bridge.attachMain(registrar.messenger())
        }
    }

    /// Whether [engine] backs the overlay that is showing, so host calls
    /// from a prewarmed or kept warm engine can be ignored.
    func isActiveOverlay(_ engine: FlutterEngine) -> Bool {
        return engines.isActive(engine)
    }

    private func serveOverlayHostApi(on engine: FlutterEngine) {
        FloatyOverlayHostApiSetup.setUp(
            binaryMessenger: engine.binaryMessenger,
            api: OverlayHostGate(plugin: self, engine: engine)
        )
    }

    private static func engineError(entryPoint: String) -> PigeonError {
        return PigeonError(
            code: "overlay_engine",
            message: "Could not start the overlay engine with entry point "
                + "'\(entryPoint)'. It must be a top-level function in "
                + "your app's main library annotated with @pragma('vm:entry-point').",
            details: nil
        )
    }

    func checkPermission() throws -> Bool {
        return true
    }

    func requestPermission(completion: @escaping (Result<Bool, any Error>) -> Void) {
        completion(.success(true))
    }

    func showChatHead(config: ChatHeadConfig, completion: @escaping (Result<Void, any Error>) -> Void) {
        overlay.tearDown()
        log.isEnabled = config.debugMode
        guard let engine = engines.acquire(for: config) else {
            completion(.failure(Self.engineError(entryPoint: config.entryPoint)))
            return
        }
        overlay.show(config, engine: engine)
        log("show entryPoint=\(config.entryPoint) flag=\(config.flag)")
        completion(.success(()))
    }

    func closeChatHead() throws {
        close()
    }

    func prewarmEngine(entryPoint: String, entryPointLibrary: String?) throws {
        guard engines.prewarm(entryPoint: entryPoint, library: entryPointLibrary) else {
            throw Self.engineError(entryPoint: entryPoint)
        }
    }

    func isChatHeadActive() throws -> Bool {
        return overlay.isActive
    }

    /// No-op: iOS shows a single bubble.
    func addChatHead(config: AddChatHeadConfig, completion: @escaping (Result<Void, any Error>) -> Void) {
        completion(.success(()))
    }

    /// No-op: iOS shows a single bubble, closed with `closeChatHead`.
    func removeChatHead(id: String) throws {
    }

    func updateBadge(count: Int64) throws {
        overlay.setBadge(Int(count))
    }

    func expandChatHead() throws {
        overlay.expand()
    }

    func collapseChatHead() throws {
        overlay.collapse()
    }

    /// No-op: the overlay engine draws the bubble's icon itself.
    func updateChatHeadIcon(id: String, rgbaBytes: FlutterStandardTypedData, width: Int64, height: Int64) throws {
    }

    func resizeContent(width: Int64, height: Int64) throws {
        overlay.resizeContent(width: width, height: height)
    }

    func updateFlag(flagIndex: Int64) throws {
        guard let flag = OverlayFlagMessage(rawValue: Int(flagIndex)) else { return }
        overlay.updateFlag(flag)
    }

    func closeOverlay() throws {
        close()
    }

    func getOverlayPosition() throws -> OverlayPositionMessage {
        let origin = overlay.frame?.origin ?? .zero
        return OverlayPositionMessage(x: Double(origin.x), y: Double(origin.y))
    }

    func updateBadgeFromOverlay(count: Int64) throws {
        overlay.setBadge(Int(count))
    }

    func getDebugInfo() throws -> [String?: Any?] {
        let frame = overlay.frame
        return [
            "isOverlayActive": overlay.isActive,
            "isExpanded": overlay.isExpanded,
            "badgeCount": overlay.badgeCount,
            "windowX": frame?.origin.x ?? 0,
            "windowY": frame?.origin.y ?? 0,
            "windowWidth": frame?.width ?? 0,
            "windowHeight": frame?.height ?? 0,
            "snapEdge": "\(overlay.geometry.snapEdge)",
            "snapMargin": Double(overlay.geometry.snapMargin),
            "panelAnchor": "\(overlay.geometry.preferredAnchor)",
            "persistPosition": overlay.persistPosition,
        ]
    }

    /// Closes the overlay: tells it that it is closing, removes the
    /// window, and reports the close to the main app when one was showing.
    private func close() {
        let wasActive = overlay.isActive
        log("close id=\(Self.chatHeadId)")
        engines.close(id: Self.chatHeadId)
        overlay.setBadge(0)
        overlay.tearDown()
        engines.detach()
        guard wasActive else { return }
        bridge.sendClosed(id: Self.chatHeadId)
    }
}

extension FloatyChatheadsPlugin: OverlayEventSink {
    func overlayTapped() {
        engines.flutterApi?.onChatHeadTapped(id: Self.chatHeadId) { _ in }
    }

    func overlayExpanded() {
        engines.flutterApi?.onChatHeadExpanded(id: Self.chatHeadId) { _ in }
    }

    func overlayCollapsed() {
        engines.flutterApi?.onChatHeadCollapsed(id: Self.chatHeadId) { _ in }
    }

    func overlayDragStarted(at origin: CGPoint) {
        engines.flutterApi?.onChatHeadDragStart(id: Self.chatHeadId, x: origin.x, y: origin.y) { _ in }
    }

    func overlayDragEnded(at origin: CGPoint) {
        engines.flutterApi?.onChatHeadDragEnd(id: Self.chatHeadId, x: origin.x, y: origin.y) { _ in }
    }
}
