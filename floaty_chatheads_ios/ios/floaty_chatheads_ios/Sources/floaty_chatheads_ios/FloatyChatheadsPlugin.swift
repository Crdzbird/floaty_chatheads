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
    private let scrim = DismissScrim()

    private var mainMessenger: FlutterBasicMessageChannel?
    private var overlayMessenger: FlutterBasicMessageChannel?

    /// Entry point the running overlay engine was started with. A re-show
    /// with the same key reuses the engine instead of cold-starting one.
    private var overlayEntryKey: String?

    /// Host app window that was key before the expanded panel took key
    /// focus, so collapse and close can hand it back.
    private weak var previousKeyWindow: UIWindow?

    /// Palette message re-sent once the overlay proves it is listening.
    private var pendingPalette: [String: Any]?

    /// Replies of main app messages forwarded to the overlay that have
    /// not been answered yet, keyed by a forward token.
    private var pendingReplies: [Int: FlutterReply] = [:]

    /// Overlay engines waiting for `onChatHeadClosed` before shutdown.
    private var closingEngines: [Int: FlutterEngine] = [:]
    private var nextToken = 0

    private static let messengerChannelName = "ni.devotion.floaty_head/messenger"
    private static let pongMessage = "_floaty_pong"
    private static let positionXKey = "floaty_chatheads_x"
    private static let positionYKey = "floaty_chatheads_y"
    private static let panelGap: CGFloat = 8
    private static let engineCloseTimeout: TimeInterval = 0.5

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

            instance.mainMessenger = FlutterBasicMessageChannel(
                name: messengerChannelName,
                binaryMessenger: registrar.messenger(),
                codec: FlutterJSONMessageCodec.sharedInstance()
            )
            instance.mainMessenger?.setMessageHandler { [weak instance] message, reply in
                MainActor.assumeIsolated {
                    guard let instance else {
                        reply(nil)
                        return
                    }
                    instance.forwardToOverlay(message, reply: reply)
                }
            }
        }
    }

    /// Forwards a main app message to the overlay. The reply is always
    /// called exactly once, with `nil` when the overlay is gone.
    private func forwardToOverlay(_ message: Any?, reply: @escaping FlutterReply) {
        guard let overlay = overlayMessenger else {
            reply(nil)
            return
        }
        let token = nextToken
        nextToken += 1
        pendingReplies[token] = reply
        overlay.sendMessage(message) { [weak self] response in
            nonisolated(unsafe) let value = response
            MainActor.assumeIsolated {
                guard let self else { return }
                self.completeReply(token: token, response: value)
            }
        }
    }

    private func completeReply(token: Int, response: Any?) {
        guard let reply = pendingReplies.removeValue(forKey: token) else { return }
        if response as? String == Self.pongMessage {
            resendPalette()
        }
        reply(response)
    }

    private func failPendingReplies() {
        let replies = Array(pendingReplies.values)
        pendingReplies.removeAll()
        replies.forEach { $0(nil) }
    }

    private func resendPalette() {
        guard let palette = pendingPalette else { return }
        pendingPalette = nil
        overlayMessenger?.sendMessage(palette, reply: nil)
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
            completion(.failure(PigeonError(
                code: "overlay_engine",
                message: "Could not start the overlay engine with entry point "
                    + "'\(config.entryPoint)'. It must be a top-level function in "
                    + "your app's main library annotated with @pragma('vm:entry-point').",
                details: nil
            )))
            return
        }
        completion(.success(()))
    }

    func closeChatHead() throws {
        destroyOverlayWindow()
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
        contentSize = CGSize(width: CGFloat(width), height: CGFloat(height))
        if isExpanded {
            var frame = window.frame
            if effectiveAnchor == .above {
                frame.origin.y += oldHeight - contentSize.height
            }
            frame.size = contentSize
            let screen = screenBounds
            frame.origin.x = min(max(frame.origin.x, 0), max(screen.width - frame.width, 0))
            frame.origin.y = min(max(frame.origin.y, 0), max(screen.height - frame.height, 0))
            window.frame = frame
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

    private var screenBounds: CGRect {
        if let scene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first {
            return scene.screen.bounds
        }
        return UIScreen.main.bounds
    }

    /// Returns `false` when the overlay engine could not start.
    private func createOverlayWindow(config: ChatHeadConfig) -> Bool {
        let entryKey = "\(config.entryPointLibrary ?? "")#\(config.entryPoint)"
        tearDownWindow()
        if overlayEntryKey != entryKey || overlayEngine == nil {
            destroyEngine()
            guard let engine = startEngine(config: config) else { return false }
            overlayEngine = engine
            overlayEntryKey = entryKey
        }
        guard let engine = overlayEngine else { return false }
        engine.viewController = nil

        currentSnapEdge = config.snapEdge
        currentSnapMargin = config.snapMargin
        currentPersistPosition = config.persistPosition
        currentEntranceAnimation = config.entranceAnimation
        currentTheme = config.theme
        currentDebugMode = config.debugMode
        currentPanelAnchor = config.panelAnchor

        contentSize = CGSize(width: 300, height: 400)
        if let w = config.contentWidth { contentSize.width = CGFloat(w) }
        if let h = config.contentHeight { contentSize.height = CGFloat(h) }

        let flutterVC = FlutterViewController(engine: engine, nibName: nil, bundle: nil)
        flutterVC.view.backgroundColor = .clear

        FloatyOverlayHostApiSetup.setUp(binaryMessenger: engine.binaryMessenger, api: self)

        overlayFlutterApi = FloatyOverlayFlutterApi(binaryMessenger: engine.binaryMessenger)

        overlayMessenger = FlutterBasicMessageChannel(
            name: Self.messengerChannelName,
            binaryMessenger: engine.binaryMessenger,
            codec: FlutterJSONMessageCodec.sharedInstance()
        )
        overlayMessenger?.setMessageHandler { [weak self] message, reply in
            MainActor.assumeIsolated {
                guard let self, let main = self.mainMessenger else {
                    reply(nil)
                    return
                }
                self.resendPalette()
                nonisolated(unsafe) let forward = reply
                main.sendMessage(message) { response in forward(response) }
            }
        }

        pendingPalette = nil
        if let palette = config.theme?.overlayPalette {
            let paletteDict: [String: Any] = ["__floaty__": "_floaty_theme", "_floaty_theme": palette]
            overlayMessenger?.sendMessage(paletteDict, reply: nil)
            pendingPalette = paletteDict
        }

        let screenBounds = self.screenBounds

        var x: CGFloat
        var y: CGFloat

        if currentPersistPosition, let savedX = UserDefaults.standard.object(forKey: FloatyChatheadsPlugin.positionXKey) as? CGFloat,
           let savedY = UserDefaults.standard.object(forKey: FloatyChatheadsPlugin.positionYKey) as? CGFloat {
            x = savedX
            y = savedY
        } else {
            x = screenBounds.width - bubbleSize.width - CGFloat(currentSnapMargin)
            y = 80
        }

        let window: UIWindow
        if let scene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first {
            window = UIWindow(windowScene: scene)
        } else {
            window = UIWindow()
        }

        window.frame = CGRect(x: x, y: y, width: bubbleSize.width, height: bubbleSize.height)
        window.windowLevel = .alert + 1
        window.rootViewController = flutterVC
        window.backgroundColor = .clear
        window.clipsToBounds = false
        window.layer.cornerRadius = 16

        OverlayThemer.apply(to: window, theme: config.theme)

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

        badge.resetColors()
        if let theme = config.theme {
            if let bg = theme.badgeColor { badge.backgroundColor = UIColor(argb: bg) }
            if let tc = theme.badgeTextColor { badge.textColor = UIColor(argb: tc) }
        }
        badge.install(on: window)

        EntranceAnimator.apply(
            to: window,
            animation: config.entranceAnimation,
            screenWidth: screenBounds.width,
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

    /// Starts a new overlay engine and registers the host app's plugins on
    /// it, so the overlay isolate can use them. Returns `nil` when the
    /// entry point cannot be run.
    private func startEngine(config: ChatHeadConfig) -> FlutterEngine? {
        let engine = FlutterEngine(name: "floaty_chatheads_overlay")
        guard engine.run(withEntrypoint: config.entryPoint, libraryURI: config.entryPointLibrary) else {
            engine.destroyContext()
            return nil
        }
        registerAppPlugins(on: engine)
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

    /// Closes the overlay for good: tells the overlay it is closing,
    /// removes the window, shuts the engine down once the overlay has
    /// answered (or after a short timeout), and reports the close to the
    /// main app when one was showing.
    private func destroyOverlayWindow() {
        let wasActive = isOverlayActive
        let closedId = currentChatHeadId
        debugLog("close id=\(closedId)")
        if let engine = overlayEngine {
            let token = nextToken
            nextToken += 1
            closingEngines[token] = engine
            overlayFlutterApi?.onChatHeadClosed(id: closedId) { [weak self] _ in
                MainActor.assumeIsolated {
                    guard let self else { return }
                    self.finishClosing(token)
                }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + Self.engineCloseTimeout) { [weak self] in
                MainActor.assumeIsolated {
                    guard let self else { return }
                    self.finishClosing(token)
                }
            }
        }
        badge.setCount(0)
        tearDownWindow()
        detachEngine()
        guard wasActive else { return }
        mainMessenger?.sendMessage([
            "__floaty__": "_floaty_closed",
            "_floaty_closed": ["id": closedId],
        ])
    }

    /// Destroys a closing overlay engine. Safe to call more than once.
    private func finishClosing(_ token: Int) {
        guard let engine = closingEngines.removeValue(forKey: token) else { return }
        engine.destroyContext()
        debugLog("overlay engine destroyed")
    }

    /// Removes the overlay window but keeps the engine running.
    private func tearDownWindow() {
        returnKeyFocus(from: overlayWindow)
        scrim.hide()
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
        overlayMessenger?.setMessageHandler(nil)
        overlayMessenger = nil
        overlayFlutterApi = nil
        overlayEngine = nil
        overlayEntryKey = nil
        pendingPalette = nil
        failPendingReplies()
        return engine
    }

    private func snapToEdge(window: UIWindow) {
        let screen = screenBounds
        let margin = CGFloat(currentSnapMargin)
        var origin = window.frame.origin

        origin.y = max(0, min(origin.y, screen.height - window.frame.height))

        switch currentSnapEdge {
        case .both:
            let midX = origin.x + window.frame.width / 2
            if midX < screen.width / 2 {
                origin.x = margin
            } else {
                origin.x = screen.width - window.frame.width - margin
            }

        case .left:
            origin.x = margin

        case .right:
            origin.x = screen.width - window.frame.width - margin

        case .none:
            origin.x = max(0, min(origin.x, screen.width - window.frame.width))
        }

        springAnimate(
            damping: 0.7,
            animations: { window.frame.origin = origin },
            completion: { [weak self] _ in
                guard let self = self else { return }
                if self.currentPersistPosition {
                    self.savePosition(origin)
                }
            }
        )
    }

    private func savePosition(_ origin: CGPoint) {
        UserDefaults.standard.set(origin.x, forKey: FloatyChatheadsPlugin.positionXKey)
        UserDefaults.standard.set(origin.y, forKey: FloatyChatheadsPlugin.positionYKey)
    }

    /// Shared spring animation for expand, collapse, and edge snapping.
    private func springAnimate(
        damping: CGFloat = 0.8,
        animations: @escaping () -> Void,
        completion: ((Bool) -> Void)? = nil
    ) {
        UIView.animate(
            withDuration: 0.3,
            delay: 0,
            usingSpringWithDamping: damping,
            initialSpringVelocity: 0.5,
            options: [],
            animations: animations,
            completion: completion
        )
    }

    private func performExpand() {
        guard let window = overlayWindow, !isExpanded else { return }
        isExpanded = true
        debugLog("expand")
        window.isAccessibilityElement = false
        takeKeyFocus(window)
        scrim.show(below: window) { [weak self] in self?.performCollapse() }

        let bubbleFrame = CGRect(origin: window.frame.origin, size: bubbleSize)
        collapsedOrigin = window.frame.origin
        effectiveAnchor = resolveAnchor(forBubble: bubbleFrame)
        let target = anchoredPanelFrame(forBubble: bubbleFrame)

        springAnimate(
            animations: { window.frame = target },
            completion: { [weak self] _ in
                guard let self = self else { return }
                self.overlayFlutterApi?.onChatHeadExpanded(id: self.currentChatHeadId) { _ in }
                UIAccessibility.post(notification: .screenChanged, argument: window)
            }
        )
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

        springAnimate(
            animations: { window.frame = CGRect(origin: origin, size: self.bubbleSize) },
            completion: { [weak self] _ in
                guard let self = self else { return }
                self.overlayFlutterApi?.onChatHeadCollapsed(id: self.currentChatHeadId) { _ in }
                UIAccessibility.post(notification: .screenChanged, argument: nil)
            }
        )
    }

    /// Resolves the configured anchor for this expand: AUTO picks below
    /// when the panel fits under the bubble, otherwise above.
    private func resolveAnchor(forBubble bubbleFrame: CGRect) -> PanelAnchorMessage {
        guard currentPanelAnchor == .auto else { return currentPanelAnchor }
        let fitsBelow =
            bubbleFrame.maxY + Self.panelGap + contentSize.height <= screenBounds.height
        return fitsBelow ? .below : .above
    }

    /// Panel frame glued to the bubble on the [effectiveAnchor] side,
    /// clamped so the panel never leaves the screen.
    private func anchoredPanelFrame(forBubble bubbleFrame: CGRect) -> CGRect {
        let screen = screenBounds
        let rawY: CGFloat
        switch effectiveAnchor {
        case .above:
            rawY = bubbleFrame.minY - Self.panelGap - contentSize.height
        case .below, .auto:
            rawY = bubbleFrame.maxY + Self.panelGap
        }
        let x = min(max(bubbleFrame.maxX - contentSize.width, 0), max(screen.width - contentSize.width, 0))
        let y = min(max(rawY, 0), max(screen.height - contentSize.height, 0))
        return CGRect(x: x, y: y, width: contentSize.width, height: contentSize.height)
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
            panOrigin = window.frame.origin
            let pos = windowPosition()
            overlayFlutterApi?.onChatHeadDragStart(id: currentChatHeadId, x: pos.x, y: pos.y) { _ in }
        case .changed:
            let newX = panOrigin.x + translation.x
            let newY = panOrigin.y + translation.y
            window.frame.origin = CGPoint(x: newX, y: newY)
            if isExpanded { collapsedOrigin = nil }
        case .ended, .cancelled:
            snapToEdge(window: window)
            let pos = windowPosition()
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

