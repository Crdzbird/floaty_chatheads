@preconcurrency import Flutter
import UIKit

/// Shows the overlay window, drags and snaps the bubble, expands it into
/// the panel and collapses it back, and keeps both in place through
/// rotations and scene resizes.
@MainActor
final class OverlayWindowController {

    private static let defaultContent = CGSize(width: 300, height: 400)

    /// Expand and collapse spring. Critically damped so the panel never
    /// grows past its content, and short because the overlay is told
    /// about the change as soon as it starts.
    private static let panelDuration: TimeInterval = 0.22
    private static let panelDamping: CGFloat = 1

    /// Edge snap spring after a drag, seeded with the release velocity.
    private static let snapDuration: TimeInterval = 0.45
    private static let snapDamping: CGFloat = 0.78

    private let store: PositionStore
    private let log: DebugLog
    private let badge = BadgeView()
    private let motion = BubbleMotion()
    private let scrim = DismissScrim()
    private let layout = SceneLayoutTracker()
    private let keyFocus = KeyWindowHandoff()
    private let gestures = BubbleGestures()

    weak var events: OverlayEventSink?

    /// Called when the overlay's scene goes away with its windows.
    var onSceneDisconnect: () -> Void = {}

    /// Called when VoiceOver's close action is performed on the bubble.
    var onClose: () -> Void = {}

    private var window: BubbleWindow?
    private(set) var isExpanded = false
    private(set) var geometry = PanelGeometry()
    private(set) var persistPosition = false
    private var contentSize = OverlayWindowController.defaultContent
    private var panOrigin: CGPoint = .zero

    /// VoiceOver text of the last show, kept until the next show.
    private(set) var semantics = BubbleSemantics()

    /// Anchor resolved once per expand; AUTO never flip-flops mid-animation.
    private var anchor: PanelAnchorMessage = .below

    /// Bubble origin captured when the panel expands so collapse restores
    /// the bubble to its pre-expand spot. Cleared when the user drags the
    /// expanded panel; collapsing then keeps the new position.
    private var collapsedOrigin: CGPoint?

    init(store: PositionStore, log: DebugLog) {
        self.store = store
        self.log = log
        gestures.isEnabled = { [weak self] in self?.isExpanded != true }
        gestures.onPan = { [weak self] gesture in self?.handlePan(gesture) }
        gestures.onTap = { [weak self] in self?.handleTap() }
        layout.onChange = { [weak self] old, new, frame in self?.relayout(from: old, to: new, frame: frame) }
        layout.onDisconnect = { [weak self] in self?.sceneDisconnected() }
    }

    /// Whether an overlay window is showing.
    var isActive: Bool { window != nil }

    /// Frame of the overlay window, `nil` when none is showing.
    var frame: CGRect? { window?.frame }

    var badgeCount: Int { badge.count }

    func setBadge(_ count: Int) {
        badge.setCount(count)
    }

    /// Area the overlay may use in its scene right now.
    private var currentBounds: BubbleBounds {
        return HostScene.bounds(for: window)
    }

    /// Shows [engine]'s view as the collapsed bubble set up by [config].
    func show(_ config: ChatHeadConfig, engine: FlutterEngine) {
        geometry = PanelGeometry(
            snapEdge: config.snapEdge,
            snapMargin: CGFloat(config.snapMargin),
            preferredAnchor: config.panelAnchor
        )
        persistPosition = config.persistPosition
        semantics = BubbleSemantics(config.semantics)
        contentSize = currentBounds.contentSize(
            width: config.contentWidth,
            height: config.contentHeight,
            fallback: Self.defaultContent
        )

        let flutterVC = OverlayViewController(engine: engine, nibName: nil, bundle: nil)
        flutterVC.view.backgroundColor = .clear
        flutterVC.isExpanded = { [weak self] in self?.isExpanded == true }
        flutterVC.collapse = { [weak self] in self?.collapse() }
        let window = BubbleWindow.inHostScene()
        let bounds = HostScene.bounds(for: window)
        let origin = geometry.startOrigin(saved: persistPosition ? store.load() : nil, in: bounds)
        window.frame = geometry.bubbleFrame(at: origin)
        window.present(flutterVC, theme: config.theme)
        gestures.install(on: window, drag: config.enableDrag)
        window.describeAsBubble(semantics)
        Self.apply(config.flag, to: window)
        self.window = window
        describeActions()
        layout.start(window, laidOutIn: bounds)

        badge.applyTheme(config.theme)
        badge.applySemantics(semantics)
        badge.install(on: window)

        EntranceAnimator.apply(
            to: window,
            animation: config.entranceAnimation,
            screenWidth: bounds.container.maxX,
            motion: motion,
        )
    }

    /// Removes the overlay window.
    func tearDown() {
        layout.stop()
        keyFocus.giveBack(from: window)
        scrim.hide()
        motion.cancel()
        badge.remove()
        window?.isHidden = true
        window?.rootViewController = nil
        window = nil
        isExpanded = false
        collapsedOrigin = nil
    }

    func updateFlag(_ flag: OverlayFlagMessage) {
        guard let window else { return }
        Self.apply(flag, to: window)
    }

    private static func apply(_ flag: OverlayFlagMessage, to window: UIWindow) {
        window.isUserInteractionEnabled = flag != .clickThrough
    }

    /// Sets the panel size from the Dart values, resizing an open panel.
    func resizeContent(width: Int64, height: Int64) {
        guard let window else { return }
        let bounds = currentBounds
        contentSize = bounds.contentSize(width: width, height: height, fallback: contentSize)
        guard isExpanded else { return }
        window.frame = geometry.resizedPanel(window.frame, content: contentSize, anchor: anchor, in: bounds)
    }

    func expand() {
        guard let window, !isExpanded else { return }
        isExpanded = true
        log("expand")
        window.isAccessibilityElement = false
        describeActions()
        keyFocus.take(window)

        let bounds = currentBounds
        let bubble = geometry.bubbleFrame(at: window.frame.origin)
        collapsedOrigin = window.frame.origin
        anchor = geometry.resolvedAnchor(bubble: bubble, content: contentSize, in: bounds)
        let target = geometry.panelFrame(bubble: bubble, content: contentSize, anchor: anchor, in: bounds)

        events?.overlayExpanded()
        scrim.show(below: window) { [weak self] in self?.collapse() }
        let announcement = semantics.announcement(expanded: true)
        motion.animate(window, to: target, duration: Self.panelDuration, dampingRatio: Self.panelDamping) {
            UIAccessibility.post(notification: .screenChanged, argument: window)
            Self.announce(announcement)
        }
    }

    func collapse() {
        guard let window, isExpanded else { return }
        isExpanded = false
        log("collapse")
        keyFocus.giveBack(from: window)
        scrim.hide()
        window.isAccessibilityElement = true
        describeActions()

        let origin = collapsedOrigin ?? window.frame.origin
        collapsedOrigin = nil

        events?.overlayCollapsed()
        let target = geometry.bubbleFrame(at: origin)
        let announcement = semantics.announcement(expanded: false)
        motion.animate(window, to: target, duration: Self.panelDuration, dampingRatio: Self.panelDamping) {
            UIAccessibility.post(notification: .screenChanged, argument: nil)
            Self.announce(announcement)
        }
    }

    /// Names the bubble's VoiceOver actions for the current state.
    private func describeActions() {
        guard let window else { return }
        window.setBubbleActions(
            semantics,
            expanded: isExpanded,
            toggle: { [weak self] in self?.toggleFromAccessibility() },
            close: { [weak self] in self?.onClose() },
        )
    }

    private func toggleFromAccessibility() {
        guard isExpanded else {
            expand()
            return
        }
        collapse()
    }

    /// Queues [text] behind the screen change VoiceOver was just told
    /// about. Does nothing for `nil`, the default.
    private static func announce(_ text: String?) {
        guard let text else { return }
        let queued = NSAttributedString(string: text, attributes: [.accessibilitySpeechQueueAnnouncement: true])
        UIAccessibility.post(notification: .announcement, argument: queued)
    }

    private func handleTap() {
        guard !isExpanded else { return }
        events?.overlayTapped()
        expand()
    }

    private func handlePan(_ gesture: UIPanGestureRecognizer) {
        guard let window else { return }
        let translation = gesture.translation(in: window)
        switch gesture.state {
        case .began:
            motion.interruptForDrag(window)
            panOrigin = window.frame.origin
            events?.overlayDragStarted(at: window.frame.origin)
        case .changed:
            window.frame.origin = CGPoint(x: panOrigin.x + translation.x, y: panOrigin.y + translation.y)
            if isExpanded { collapsedOrigin = nil }
        case .ended, .cancelled:
            let velocity = gesture.state == .ended ? gesture.velocity(in: window) : .zero
            events?.overlayDragEnded(at: snapToEdge(window, velocity: velocity))
        default:
            break
        }
    }

    /// Snaps the bubble to its edge with a spring seeded by the drag's
    /// release [velocity], aiming where a fling would coast. Returns the
    /// resting origin.
    private func snapToEdge(_ window: UIWindow, velocity: CGPoint) -> CGPoint {
        let bounds = currentBounds
        layout.laidOut(in: bounds)
        let coast = CGVector(
            dx: BubbleMotion.projectedDistance(velocity.x),
            dy: BubbleMotion.projectedDistance(velocity.y)
        )
        let origin = geometry.snapTarget(window.frame.origin, size: window.frame.size, coast: coast, in: bounds)
        if persistPosition { store.save(origin) }
        motion.animate(
            window,
            to: CGRect(origin: origin, size: window.frame.size),
            velocity: velocity,
            duration: Self.snapDuration,
            dampingRatio: Self.snapDamping
        )
        return origin
    }

    private func sceneDisconnected() {
        log("scene disconnected")
        onSceneDisconnect()
    }

    /// Carries the overlay to the same relative spot in [new] bounds,
    /// from [frame] in [old] bounds.
    private func relayout(from old: BubbleBounds, to new: BubbleBounds, frame: CGRect) {
        guard let window else { return }
        log("geometry changed to \(new.area)")
        motion.cancel()
        scrim.fitScene()
        guard isExpanded else {
            window.frame.origin = geometry.rehomedBubble(frame.origin, from: old, to: new)
            if persistPosition { store.save(window.frame.origin) }
            return
        }
        guard let bubbleOrigin = collapsedOrigin else {
            window.frame = geometry.rehomedPanel(frame, content: contentSize, from: old, to: new)
            return
        }
        let origin = geometry.rehomedBubble(bubbleOrigin, from: old, to: new)
        collapsedOrigin = origin
        let bubble = geometry.bubbleFrame(at: origin)
        anchor = geometry.resolvedAnchor(bubble: bubble, content: contentSize, in: new)
        window.frame = geometry.panelFrame(bubble: bubble, content: contentSize, anchor: anchor, in: new)
    }
}
