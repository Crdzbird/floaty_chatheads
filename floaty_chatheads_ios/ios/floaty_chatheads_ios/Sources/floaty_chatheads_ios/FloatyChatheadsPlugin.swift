@preconcurrency import Flutter
import UIKit

@MainActor
public final class FloatyChatheadsPlugin: NSObject, FlutterPlugin, @preconcurrency FloatyHostApi, @preconcurrency FloatyOverlayHostApi {

    private var overlayWindow: UIWindow?
    private var overlayEngine: FlutterEngine?
    private var overlayFlutterApi: FloatyOverlayFlutterApi?
    private var panOrigin: CGPoint = .zero
    private var contentSize: CGSize = CGSize(width: 300, height: 400)
    private let bubbleSize = CGSize(width: 64, height: 64)
    private var isOverlayActive = false
    private var isExpanded = false
    private var currentChatHeadId: String = "default"

    private var currentSnapEdge: SnapEdgeMessage = .both
    private var currentSnapMargin: Double = 16.0
    private var currentPersistPosition: Bool = false
    private var currentEntranceAnimation: EntranceAnimationMessage = .fade
    private var currentTheme: ChatHeadThemeMessage?
    private var currentDebugMode: Bool = false
    private var currentPanelAnchor: PanelAnchorMessage = .below

    /// Anchor resolved once per expand; AUTO never flip-flops mid-animation.
    private var effectiveAnchor: PanelAnchorMessage = .below

    /// Bubble origin captured when the panel expands so collapse restores
    /// the bubble to its pre-expand spot. Cleared when the user drags the
    /// expanded panel; collapsing then keeps the new position.
    private var collapsedOrigin: CGPoint?

    private let badge = BadgeView()
    private let relay = MessengerRelay()
    private let motion = BubbleMotion()
    private let scrim = DismissScrim()
    private let engines = OverlayEngineCache(releaseDelay: FloatyChatheadsPlugin.engineCloseTimeout)
    private let sceneObserver = SceneObserver()

    /// Bounds the overlay was last laid out in, so a geometry change can
    /// carry the bubble to the same relative spot in the new bounds.
    private var layoutBounds: BubbleBounds?

    /// Overlay frame captured just before a geometry change, in the
    /// coordinate space of [layoutBounds]. UIKit re-expresses window
    /// frames in the new space during a rotation, so the move is worked
    /// out from this frame instead.
    private var frameBeforeGeometryChange: CGRect?

    /// Entry point the running overlay engine was started with. A re-show
    /// with the same key reuses the engine instead of cold-starting one.
    private var overlayEntryKey: String?

    /// How long the overlay engine stays alive after a close, from the
    /// last `keepEngineWarmMs`. Zero destroys it on close.
    private var keepWarmInterval: TimeInterval = 0

    /// Host app window that was key before the expanded panel took key
    /// focus, so collapse and close can hand it back.
    private weak var previousKeyWindow: UIWindow?

    private static let positionXKey = "floaty_chatheads_x"
    private static let positionYKey = "floaty_chatheads_y"
    private static let panelGap: CGFloat = 8
    private static let engineCloseTimeout: TimeInterval = 0.5

    /// Expand and collapse spring. Critically damped so the panel never
    /// grows past its content, and short because the overlay is told
    /// about the change as soon as it starts.
    private static let panelDuration: TimeInterval = 0.22
    private static let panelDamping: CGFloat = 1

    /// Edge snap spring after a drag, seeded with the release velocity.
    private static let snapDuration: TimeInterval = 0.45
    private static let snapDamping: CGFloat = 0.78

    /// Set while the host app's plugins are registered on the overlay
    /// engine, so that registration does not create a second plugin.
    private static var registeringOverlayPlugins = false
    private static weak var mainInstance: FloatyChatheadsPlugin?

    /// Registers the plugin. It is `nonisolated` to satisfy FlutterPlugin's
    /// static registration requirement; instance methods are @MainActor-isolated.
    nonisolated public static func register(with registrar: FlutterPluginRegistrar) {
        MainActor.assumeIsolated {
            if registeringOverlayPlugins {
                if let main = mainInstance {
                    FloatyHostApiSetup.setUp(binaryMessenger: registrar.messenger(), api: main)
                }
                return
            }
            let instance = FloatyChatheadsPlugin()
            mainInstance = instance
            FloatyHostApiSetup.setUp(binaryMessenger: registrar.messenger(), api: instance)
            instance.relay.attachMain(registrar.messenger())
            instance.engines.onDestroyed = { [weak instance] in
                instance?.debugLog("overlay engine destroyed")
            }
        }
    }

    /// Key identifying an overlay entry point, so engines can be reused.
    static func entryKey(entryPoint: String, library: String?) -> String {
        return "\(library ?? "")#\(entryPoint)"
    }

    /// Whether [engine] backs the overlay that is showing, so host calls
    /// from a prewarmed or kept warm engine can be ignored.
    func isActiveOverlay(_ engine: FlutterEngine) -> Bool {
        return overlayEngine === engine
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

    private func debugLog(_ message: String) {
        guard currentDebugMode else { return }
        print("[floaty_chatheads] \(message)")
    }

    func checkPermission() throws -> Bool {
        return true
    }

    func requestPermission(completion: @escaping (Result<Bool, any Error>) -> Void) {
        completion(.success(true))
    }

    func showChatHead(config: ChatHeadConfig, completion: @escaping (Result<Void, any Error>) -> Void) {
        guard createOverlayWindow(config: config) else {
            completion(.failure(Self.engineError(entryPoint: config.entryPoint)))
            return
        }
        completion(.success(()))
    }

    func closeChatHead() throws {
        destroyOverlayWindow()
    }

    /// Starts the overlay engine for an entry point ahead of `showChatHead`
    /// and holds it until a show takes it. Does nothing when an engine for
    /// that entry point is already running, shown or held.
    func prewarmEngine(entryPoint: String, entryPointLibrary: String?) throws {
        let key = Self.entryKey(entryPoint: entryPoint, library: entryPointLibrary)
        if overlayEngine != nil, overlayEntryKey == key { return }
        if engines.keepIndefinitely(key: key) { return }
        guard let engine = startEngine(entryPoint: entryPoint, library: entryPointLibrary) else {
            throw Self.engineError(entryPoint: entryPoint)
        }
        engines.hold(engine, key: key, keepFor: nil, justClosed: false)
        debugLog("prewarm entryPoint=\(entryPoint)")
    }

    func isChatHeadActive() throws -> Bool {
        return isOverlayActive
    }

    /// No-op: multi-chathead is not supported on iOS, the overlay shows a
    /// single bubble managed by the UIWindow.
    func addChatHead(config: AddChatHeadConfig, completion: @escaping (Result<Void, any Error>) -> Void) {
        completion(.success(()))
    }

    /// No-op: multi-chathead is not supported on iOS. Use closeChatHead()
    /// to remove the single overlay.
    func removeChatHead(id: String) throws {
    }

    func updateBadge(count: Int64) throws {
        badge.setCount(Int(count))
    }

    func expandChatHead() throws {
        performExpand()
    }

    func collapseChatHead() throws {
        performCollapse()
    }

    /// No-op on iOS: the chathead bubble is a FlutterViewController, so
    /// widget-based icons render directly via the overlay engine.
    func updateChatHeadIcon(id: String, rgbaBytes: FlutterStandardTypedData, width: Int64, height: Int64) throws {
    }

    func resizeContent(width: Int64, height: Int64) throws {
        guard let window = overlayWindow else { return }
        let oldHeight = window.frame.height
        contentSize = currentBounds.contentSize(width: width, height: height, fallback: contentSize)
        if isExpanded {
            var frame = window.frame
            if effectiveAnchor == .above {
                frame.origin.y += oldHeight - contentSize.height
            }
            frame.size = contentSize
            window.frame = currentBounds.clampedPanel(frame)
        }
    }

    func updateFlag(flagIndex: Int64) throws {
        guard let window = overlayWindow,
              let flag = OverlayFlagMessage(rawValue: Int(flagIndex)) else { return }
        applyFlag(flag, to: window)
    }

    func closeOverlay() throws {
        destroyOverlayWindow()
    }

    func getOverlayPosition() throws -> [String?: Any?] {
        let origin = windowPosition()
        return ["x": Double(origin.x), "y": Double(origin.y)]
    }

    /// Current window origin (0,0 when no overlay).
    private func windowPosition() -> CGPoint {
        return overlayWindow?.frame.origin ?? .zero
    }

    func updateBadgeFromOverlay(count: Int64) throws {
        badge.setCount(Int(count))
    }

    func getDebugInfo() throws -> [String?: Any?] {
        return [
            "isOverlayActive": isOverlayActive,
            "isExpanded": isExpanded,
            "badgeCount": badge.count,
            "windowX": overlayWindow?.frame.origin.x ?? 0,
            "windowY": overlayWindow?.frame.origin.y ?? 0,
            "windowWidth": overlayWindow?.frame.width ?? 0,
            "windowHeight": overlayWindow?.frame.height ?? 0,
            "snapEdge": "\(currentSnapEdge)",
            "snapMargin": currentSnapMargin,
            "panelAnchor": "\(currentPanelAnchor)",
            "persistPosition": currentPersistPosition,
        ]
    }

    /// Area the overlay may use in its scene right now.
    private var currentBounds: BubbleBounds {
        return HostScene.bounds(for: overlayWindow)
    }

    /// Origin saved by `persistPosition`, or `nil` when none was saved.
    private func savedPosition() -> CGPoint? {
        let defaults = UserDefaults.standard
        guard let x = defaults.object(forKey: Self.positionXKey) as? Double,
              let y = defaults.object(forKey: Self.positionYKey) as? Double else { return nil }
        return CGPoint(x: x, y: y)
    }

    /// Returns `false` when the overlay engine could not start.
    private func createOverlayWindow(config: ChatHeadConfig) -> Bool {
        let entryKey = Self.entryKey(entryPoint: config.entryPoint, library: config.entryPointLibrary)
        tearDownWindow()
        currentDebugMode = config.debugMode
        if overlayEntryKey != entryKey || overlayEngine == nil {
            destroyEngine()
            let held = engines.take(key: entryKey)
            guard let engine = held ?? startEngine(
                entryPoint: config.entryPoint,
                library: config.entryPointLibrary
            ) else { return false }
            debugLog(held == nil ? "engine started" : "reusing warm engine")
            overlayEngine = engine
            overlayEntryKey = entryKey
        }
        guard let engine = overlayEngine else { return false }
        engine.viewController = nil
        keepWarmInterval = max(0, TimeInterval(config.keepEngineWarmMs ?? 0) / 1000)

        currentSnapEdge = config.snapEdge
        currentSnapMargin = config.snapMargin
        currentPersistPosition = config.persistPosition
        currentEntranceAnimation = config.entranceAnimation
        currentTheme = config.theme
        currentPanelAnchor = config.panelAnchor

        contentSize = currentBounds.contentSize(
            width: config.contentWidth,
            height: config.contentHeight,
            fallback: CGSize(width: 300, height: 400)
        )

        let flutterVC = FlutterViewController(engine: engine, nibName: nil, bundle: nil)
        flutterVC.view.backgroundColor = .clear

        overlayFlutterApi = FloatyOverlayFlutterApi(binaryMessenger: engine.binaryMessenger)
        relay.attachOverlay(engine.binaryMessenger, palette: config.theme?.overlayPalette)

        let scene = HostScene.resolve()
        let window = scene.map { BubbleWindow(windowScene: $0) } ?? BubbleWindow()
        let bounds = HostScene.bounds(for: window)
        let origin = bounds.restored(
            currentPersistPosition ? savedPosition() : nil,
            size: bubbleSize,
            edge: currentSnapEdge,
            margin: CGFloat(currentSnapMargin)
        )
        window.frame = CGRect(origin: origin, size: bubbleSize)
        layoutBounds = bounds
        window.windowLevel = .alert + 1
        window.rootViewController = flutterVC
        window.backgroundColor = .clear
        window.clipsToBounds = false
        window.layer.cornerRadius = 16

        OverlayThemer.apply(to: window, theme: config.theme)
        window.updateShadowPath()

        if config.enableDrag {
            let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
            pan.delegate = self
            window.addGestureRecognizer(pan)
        }

        let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
        tap.cancelsTouchesInView = false
        tap.delaysTouchesEnded = false
        tap.delegate = self
        window.addGestureRecognizer(tap)

        window.isAccessibilityElement = true
        window.accessibilityLabel = NSLocalizedString(
            "Chat bubble",
            comment: "Accessibility label of the collapsed chathead bubble",
        )
        window.accessibilityTraits = .button

        applyFlag(config.flag, to: window)

        overlayWindow = window
        isOverlayActive = true
        observeScene(of: window)

        badge.resetColors()
        if let theme = config.theme {
            if let bg = theme.badgeColor { badge.backgroundColor = UIColor(argb: bg) }
            if let tc = theme.badgeTextColor { badge.textColor = UIColor(argb: tc) }
        }
        badge.install(on: window)

        EntranceAnimator.apply(
            to: window,
            animation: config.entranceAnimation,
            screenWidth: bounds.container.maxX,
            motion: motion,
        )
        debugLog("show entryPoint=\(config.entryPoint) flag=\(config.flag)")
        return true
    }

    private func applyFlag(_ flag: OverlayFlagMessage, to window: UIWindow) {
        switch flag {
        case .clickThrough:
            window.isUserInteractionEnabled = false
        case .focusPointer, .defaultFlag:
            window.isUserInteractionEnabled = true
        }
    }

    /// Makes the overlay window key so the expanded panel can take text
    /// input, remembering the host app window that held key focus.
    private func takeKeyFocus(_ window: UIWindow) {
        guard !window.isKeyWindow else { return }
        previousKeyWindow = window.windowScene?.windows.first { $0.isKeyWindow }
        window.makeKey()
    }

    /// Hands key focus back to the host app window that held it before
    /// the panel expanded.
    private func returnKeyFocus(from window: UIWindow?) {
        let previous = previousKeyWindow
        previousKeyWindow = nil
        guard let window, window.isKeyWindow else { return }
        window.endEditing(true)
        let target = previous ?? window.windowScene?.windows.first { $0 !== window && !$0.isHidden }
        target?.makeKey()
    }

    /// Starts a new overlay engine, registers the host app's plugins on it
    /// so the overlay isolate can use them, and answers its overlay host
    /// calls through a gate that ignores them while the engine is not the
    /// one showing. Returns `nil` when the entry point cannot be run.
    private func startEngine(entryPoint: String, library: String?) -> FlutterEngine? {
        let engine = FlutterEngine(name: "floaty_chatheads_overlay")
        guard engine.run(withEntrypoint: entryPoint, libraryURI: library) else {
            engine.destroyContext()
            return nil
        }
        registerAppPlugins(on: engine)
        FloatyOverlayHostApiSetup.setUp(
            binaryMessenger: engine.binaryMessenger,
            api: OverlayHostGate(plugin: self, engine: engine)
        )
        return engine
    }

    private func registerAppPlugins(on engine: FlutterEngine) {
        let selector = NSSelectorFromString("registerWithRegistry:")
        guard let registrant = NSClassFromString("GeneratedPluginRegistrant") else { return }
        let registrantClass = registrant as AnyObject
        guard registrantClass.responds(to: selector) else { return }
        Self.registeringOverlayPlugins = true
        defer { Self.registeringOverlayPlugins = false }
        _ = registrantClass.perform(selector, with: engine)
    }

    /// Closes the overlay: tells the overlay it is closing, removes the
    /// window, and reports the close to the main app when one was showing.
    /// The engine is shut down once the overlay has answered (or after a
    /// short timeout), or with `keepEngineWarmMs` held for a re-show of
    /// the same entry point until that time passes.
    private func destroyOverlayWindow() {
        let wasActive = isOverlayActive
        let closedId = currentChatHeadId
        debugLog("close id=\(closedId)")
        if let engine = overlayEngine {
            if keepWarmInterval > 0, let key = overlayEntryKey {
                engines.hold(engine, key: key, keepFor: keepWarmInterval, justClosed: true)
                overlayFlutterApi?.onChatHeadClosed(id: closedId) { _ in }
                debugLog("keeping engine warm for \(keepWarmInterval)s")
            } else {
                let token = engines.retire(engine, after: Self.engineCloseTimeout)
                overlayFlutterApi?.onChatHeadClosed(id: closedId) { [weak self] _ in
                    MainActor.assumeIsolated {
                        self?.engines.finish(token)
                    }
                }
            }
        }
        badge.setCount(0)
        tearDownWindow()
        detachEngine()
        guard wasActive else { return }
        relay.sendToMain([
            "__floaty__": "_floaty_closed",
            "_floaty_closed": ["id": closedId],
        ])
    }

    /// Removes the overlay window but keeps the engine running.
    private func tearDownWindow() {
        sceneObserver.stop()
        layoutBounds = nil
        returnKeyFocus(from: overlayWindow)
        scrim.hide()
        motion.cancel()
        badge.remove()
        overlayWindow?.isHidden = true
        overlayWindow?.rootViewController = nil
        overlayWindow = nil
        isOverlayActive = false
        isExpanded = false
        collapsedOrigin = nil
    }

    private func destroyEngine() {
        detachEngine()?.destroyContext()
    }

    /// Drops every reference to the overlay engine without destroying
    /// it, answering in-flight forwarded messages with `nil`.
    @discardableResult
    private func detachEngine() -> FlutterEngine? {
        let engine = overlayEngine
        relay.detachOverlay()
        overlayFlutterApi = nil
        overlayEngine = nil
        overlayEntryKey = nil
        return engine
    }

    /// Snaps the bubble to its edge with a spring seeded by the drag's
    /// release [velocity], aiming where a fling would coast. Returns the
    /// resting origin.
    private func snapToEdge(window: UIWindow, velocity: CGPoint) -> CGPoint {
        let bounds = currentBounds
        layoutBounds = bounds
        var projected = window.frame.origin
        if currentSnapEdge != .none {
            projected.x += BubbleMotion.projectedDistance(velocity.x)
            projected.y += BubbleMotion.projectedDistance(velocity.y)
        }
        let origin = bounds.snapped(
            projected,
            size: window.frame.size,
            edge: currentSnapEdge,
            margin: CGFloat(currentSnapMargin)
        )
        if currentPersistPosition {
            savePosition(origin)
        }
        motion.animate(
            window,
            to: CGRect(origin: origin, size: window.frame.size),
            velocity: velocity,
            duration: Self.snapDuration,
            dampingRatio: Self.snapDamping
        )
        return origin
    }

    private func savePosition(_ origin: CGPoint) {
        UserDefaults.standard.set(origin.x, forKey: FloatyChatheadsPlugin.positionXKey)
        UserDefaults.standard.set(origin.y, forKey: FloatyChatheadsPlugin.positionYKey)
    }

    private func performExpand() {
        guard let window = overlayWindow, !isExpanded else { return }
        isExpanded = true
        debugLog("expand")
        window.isAccessibilityElement = false
        takeKeyFocus(window)

        let bubbleFrame = CGRect(origin: window.frame.origin, size: bubbleSize)
        collapsedOrigin = window.frame.origin
        effectiveAnchor = resolveAnchor(forBubble: bubbleFrame)
        let target = anchoredPanelFrame(forBubble: bubbleFrame)

        overlayFlutterApi?.onChatHeadExpanded(id: currentChatHeadId) { _ in }
        scrim.show(below: window) { [weak self] in self?.performCollapse() }
        motion.animate(
            window,
            to: target,
            duration: Self.panelDuration,
            dampingRatio: Self.panelDamping
        ) {
            UIAccessibility.post(notification: .screenChanged, argument: window)
        }
    }

    private func performCollapse() {
        guard let window = overlayWindow, isExpanded else { return }
        isExpanded = false
        debugLog("collapse")
        returnKeyFocus(from: window)
        scrim.hide()
        window.isAccessibilityElement = true

        let origin = collapsedOrigin ?? window.frame.origin
        collapsedOrigin = nil

        overlayFlutterApi?.onChatHeadCollapsed(id: currentChatHeadId) { _ in }
        motion.animate(
            window,
            to: CGRect(origin: origin, size: bubbleSize),
            duration: Self.panelDuration,
            dampingRatio: Self.panelDamping
        ) {
            UIAccessibility.post(notification: .screenChanged, argument: nil)
        }
    }

    /// Resolves the configured anchor for this expand: AUTO picks below
    /// when the panel fits under the bubble, otherwise above.
    private func resolveAnchor(forBubble bubbleFrame: CGRect) -> PanelAnchorMessage {
        guard currentPanelAnchor == .auto else { return currentPanelAnchor }
        let fitsBelow = currentBounds.fitsBelow(
            bubble: bubbleFrame,
            height: contentSize.height,
            gap: Self.panelGap
        )
        return fitsBelow ? .below : .above
    }

    /// Panel frame glued to the bubble on the [effectiveAnchor] side,
    /// clamped so the panel stays inside the safe area.
    private func anchoredPanelFrame(forBubble bubbleFrame: CGRect) -> CGRect {
        return currentBounds.panelFrame(
            bubble: bubbleFrame,
            content: contentSize,
            above: effectiveAnchor == .above,
            gap: Self.panelGap
        )
    }

    /// Watches the scene [window] lives in for geometry changes and for
    /// the scene disconnecting.
    private func observeScene(of window: UIWindow) {
        guard let scene = window.windowScene else { return }
        sceneObserver.start(
            scene,
            onWillChange: { [weak self] in self?.captureFrameBeforeGeometryChange() },
            onGeometry: { [weak self] in self?.handleGeometryChange() },
            onDisconnect: { [weak self] in self?.handleSceneDisconnect() }
        )
    }

    /// Closes the overlay when its scene goes away with its windows.
    private func handleSceneDisconnect() {
        debugLog("scene disconnected")
        destroyOverlayWindow()
    }

    /// Remembers where the overlay is before UIKit moves it into the new
    /// coordinate space. Keeps the first capture until it is used.
    private func captureFrameBeforeGeometryChange() {
        guard frameBeforeGeometryChange == nil, let window = overlayWindow else { return }
        frameBeforeGeometryChange = window.frame
    }

    /// Carries the overlay to the same relative spot in the new bounds
    /// after a rotation or a Split View or Stage Manager resize.
    private func handleGeometryChange() {
        let before = frameBeforeGeometryChange
        frameBeforeGeometryChange = nil
        guard let window = overlayWindow, let old = layoutBounds else { return }
        let bounds = currentBounds
        guard bounds != old else { return }
        layoutBounds = bounds
        debugLog("geometry changed to \(bounds.area)")
        motion.cancel()
        scrim.fitScene()
        let frame = before ?? window.frame
        guard isExpanded else {
            window.frame.origin = rehomedBubble(frame.origin, from: old, to: bounds)
            if currentPersistPosition { savePosition(window.frame.origin) }
            return
        }
        guard let bubbleOrigin = collapsedOrigin else {
            let origin = bounds.rehomed(frame.origin, size: frame.size, from: old)
            window.frame = bounds.clampedPanel(CGRect(origin: origin, size: contentSize))
            return
        }
        let origin = rehomedBubble(bubbleOrigin, from: old, to: bounds)
        collapsedOrigin = origin
        let bubble = CGRect(origin: origin, size: bubbleSize)
        effectiveAnchor = resolveAnchor(forBubble: bubble)
        window.frame = anchoredPanelFrame(forBubble: bubble)
    }

    /// Bubble [origin] moved from [old] to [new] bounds and snapped to
    /// its edge there.
    private func rehomedBubble(_ origin: CGPoint, from old: BubbleBounds, to new: BubbleBounds) -> CGPoint {
        return new.snapped(
            new.rehomed(origin, size: bubbleSize, from: old),
            size: bubbleSize,
            edge: currentSnapEdge,
            margin: CGFloat(currentSnapMargin)
        )
    }

    /// Handles the drag gesture. It is `nonisolated` so the ObjC gesture
    /// dispatch calls it synchronously, avoiding a MainActor executor hop
    /// that would cause visible lag during drag.
    @objc nonisolated private func handlePan(_ gesture: UIPanGestureRecognizer) {
        MainActor.assumeIsolated {
            self.handlePanOnMain(gesture)
        }
    }

    private func handlePanOnMain(_ gesture: UIPanGestureRecognizer) {
        guard let window = overlayWindow else { return }
        let translation = gesture.translation(in: window)

        switch gesture.state {
        case .began:
            motion.interruptForDrag(window)
            panOrigin = window.frame.origin
            let pos = windowPosition()
            overlayFlutterApi?.onChatHeadDragStart(id: currentChatHeadId, x: pos.x, y: pos.y) { _ in }
        case .changed:
            let newX = panOrigin.x + translation.x
            let newY = panOrigin.y + translation.y
            window.frame.origin = CGPoint(x: newX, y: newY)
            if isExpanded { collapsedOrigin = nil }
        case .ended, .cancelled:
            let velocity = gesture.state == .ended ? gesture.velocity(in: window) : .zero
            let pos = snapToEdge(window: window, velocity: velocity)
            overlayFlutterApi?.onChatHeadDragEnd(id: currentChatHeadId, x: pos.x, y: pos.y) { _ in }
        default:
            break
        }
    }

    @objc private func handleTap(_ gesture: UITapGestureRecognizer) {
        guard !isExpanded, gesture.state == .ended else { return }
        overlayFlutterApi?.onChatHeadTapped(id: currentChatHeadId) { _ in }
        performExpand()
    }
}

extension FloatyChatheadsPlugin: UIGestureRecognizerDelegate {
    /// The bubble's drag and tap recognizers only run while collapsed, so
    /// the expanded panel receives every touch.
    public func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        return !isExpanded
    }

    /// Withholds touches from the bubble's recognizers while expanded.
    public func gestureRecognizer(
        _ gestureRecognizer: UIGestureRecognizer,
        shouldReceive touch: UITouch
    ) -> Bool {
        return !isExpanded
    }

    /// Lets the bubble's tap fire together with system tap recognizers on
    /// the window, such as the double-tap interaction, which would
    /// otherwise win the touch and swallow the tap.
    public func gestureRecognizer(
        _ gestureRecognizer: UIGestureRecognizer,
        shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer
    ) -> Bool {
        return gestureRecognizer is UITapGestureRecognizer
    }
}

