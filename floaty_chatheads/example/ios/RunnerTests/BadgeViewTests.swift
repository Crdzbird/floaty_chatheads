import Flutter
import UIKit
import XCTest

@testable import floaty_chatheads_ios

@MainActor
final class BadgeViewTests: XCTestCase {
    private func pill(in window: UIWindow) -> UIView? {
        window.subviews.first { view in view.subviews.contains { $0 is UILabel } }
    }

    private func label(in window: UIWindow) -> UILabel? {
        pill(in: window)?.subviews.compactMap { $0 as? UILabel }.first
    }

    func testHiddenUntilACountIsSet() {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 64, height: 64))
        let badge = BadgeView()
        badge.install(on: window)
        XCTAssertEqual(pill(in: window)?.isHidden, true)
        badge.setCount(3)
        XCTAssertEqual(pill(in: window)?.isHidden, false)
        XCTAssertEqual(label(in: window)?.text, "3")
        badge.setCount(0)
        XCTAssertEqual(pill(in: window)?.isHidden, true)
    }

    func testCapsLargeCounts() {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 64, height: 64))
        let badge = BadgeView()
        badge.install(on: window)
        badge.setCount(150)
        XCTAssertEqual(label(in: window)?.text, "99+")
        XCTAssertEqual(badge.count, 150)
    }

    func testKeepsTheCountAcrossInstall() {
        let badge = BadgeView()
        badge.setCount(4)
        let first = UIWindow(frame: CGRect(x: 0, y: 0, width: 64, height: 64))
        badge.install(on: first)
        XCTAssertEqual(label(in: first)?.text, "4")
        let second = UIWindow(frame: CGRect(x: 0, y: 0, width: 64, height: 64))
        badge.install(on: second)
        XCTAssertNil(label(in: first))
        XCTAssertEqual(pill(in: second)?.isHidden, false)
        XCTAssertEqual(label(in: second)?.text, "4")
    }

    func testFollowsTheTopRightCornerWhenTheWindowShrinks() {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 400))
        let badge = BadgeView()
        badge.install(on: window)
        badge.setCount(2)
        window.frame = CGRect(x: 0, y: 0, width: 64, height: 64)
        XCTAssertEqual(pill(in: window)?.frame.midX ?? 0, 64, accuracy: 0.5)
        XCTAssertEqual(pill(in: window)?.frame.midY ?? 0, 0, accuracy: 0.5)
    }

    func testDrawsARoundedPillBehindAClearLabelWithoutClipping() {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 64, height: 64))
        let badge = BadgeView()
        badge.backgroundColor = .blue
        badge.install(on: window)
        badge.setCount(5)
        let badgePill = pill(in: window)
        let badgeLabel = label(in: window)
        XCTAssertEqual(badgePill?.layer.backgroundColor, UIColor.blue.cgColor)
        XCTAssertEqual(badgePill?.layer.masksToBounds, false)
        XCTAssertEqual(badgePill?.layer.cornerRadius ?? 0, (badgePill?.bounds.height ?? 0) / 2, accuracy: 0.01)
        XCTAssertEqual(badgeLabel?.backgroundColor, .clear)
        XCTAssertEqual(badgeLabel?.isOpaque, false)
        XCTAssertEqual(badgeLabel?.frame, badgePill?.bounds)
    }

    func testAThemeSetsTheColorsAndANewOneRestoresTheDefaults() {
        let badge = BadgeView()
        badge.applyTheme(ChatHeadThemeMessage(badgeColor: 0xFF00_00FF, badgeTextColor: 0xFF00_0000))
        XCTAssertEqual(badge.backgroundColor, UIColor(argb: 0xFF00_00FF))
        XCTAssertEqual(badge.textColor, UIColor(argb: 0xFF00_0000))
        badge.applyTheme(nil)
        XCTAssertEqual(badge.backgroundColor, .red)
        XCTAssertEqual(badge.textColor, .white)
    }

    func testReadsTheCountWithTheDefaultOrTheAppsBadgeText() {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 64, height: 64))
        let badge = BadgeView()
        badge.install(on: window)
        badge.setCount(3)
        XCTAssertEqual(window.accessibilityValue, "3 notifications")
        badge.applySemantics(BubbleSemantics(ChatHeadSemanticsMessage(badge: "{count} unread")))
        badge.setCount(150)
        XCTAssertEqual(window.accessibilityValue, "150 unread")
        badge.setCount(0)
        XCTAssertNil(window.accessibilityValue)
    }

    func testRemoveDetachesTheLabel() {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 64, height: 64))
        let badge = BadgeView()
        badge.install(on: window)
        badge.remove()
        XCTAssertNil(pill(in: window))
    }
}

@MainActor
final class BubbleWindowTests: XCTestCase {
    func testSquareBoundsCastARoundShadow() {
        let bounds = CGRect(x: 0, y: 0, width: 64, height: 64)
        let path = BubbleWindow.shadowPath(for: bounds, cornerRadius: 16)
        XCTAssertEqual(path.boundingBox, bounds)
        XCTAssertFalse(path.contains(CGPoint(x: 6, y: 6)))
        XCTAssertTrue(path.contains(CGPoint(x: 32, y: 32)))
    }

    func testPanelBoundsCastARoundedRectangle() {
        let bounds = CGRect(x: 0, y: 0, width: 300, height: 400)
        let path = BubbleWindow.shadowPath(for: bounds, cornerRadius: 16)
        XCTAssertEqual(path.boundingBox, bounds)
        XCTAssertFalse(path.contains(CGPoint(x: 1, y: 1)))
        XCTAssertTrue(path.contains(CGPoint(x: 6, y: 6)))
    }

    func testFollowsTheBoundsWhenAShadowIsShown() {
        let window = BubbleWindow(frame: CGRect(x: 0, y: 0, width: 64, height: 64))
        window.layer.cornerRadius = 16
        window.layer.shadowOpacity = 0.3
        window.updateShadowPath()
        XCTAssertEqual(window.layer.shadowPath?.boundingBox, CGRect(x: 0, y: 0, width: 64, height: 64))
        window.frame = CGRect(x: 10, y: 10, width: 300, height: 400)
        window.layoutIfNeeded()
        XCTAssertEqual(window.layer.shadowPath?.boundingBox, CGRect(x: 0, y: 0, width: 300, height: 400))
    }

    func testSkipsThePathWithoutAShadow() {
        let window = BubbleWindow(frame: CGRect(x: 0, y: 0, width: 64, height: 64))
        window.updateShadowPath()
        XCTAssertNil(window.layer.shadowPath)
    }
}

@MainActor
final class BubbleMotionTests: XCTestCase {
    func testRelativeVelocityIsScaledByTheDistanceLeft() {
        XCTAssertEqual(BubbleMotion.relative(500, from: 0, to: 100), 5, accuracy: 0.001)
        XCTAssertEqual(BubbleMotion.relative(-500, from: 0, to: 100), -5, accuracy: 0.001)
        XCTAssertEqual(BubbleMotion.relative(500, from: 50, to: 50), 0)
        XCTAssertEqual(BubbleMotion.relative(100_000, from: 0, to: 10), 30, accuracy: 0.001)
    }

    func testProjectionCoastsInTheFlingDirection() {
        XCTAssertGreaterThan(BubbleMotion.projectedDistance(1000), 0)
        XCTAssertLessThan(BubbleMotion.projectedDistance(-1000), 0)
        XCTAssertEqual(BubbleMotion.projectedDistance(0), 0)
    }

    func testAnimateSetsTheTargetFrame() {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 64, height: 64))
        let motion = BubbleMotion()
        let target = CGRect(x: 200, y: 80, width: 64, height: 64)
        motion.animate(window, to: target, velocity: CGPoint(x: 800, y: 0), duration: 0.3, dampingRatio: 0.8)
        XCTAssertEqual(window.frame, target)
        motion.cancel()
        XCTAssertFalse(motion.isAnimating)
    }

    func testDragFinishesARunningResize() {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 400))
        let motion = BubbleMotion()
        let target = CGRect(x: 236, y: 0, width: 64, height: 64)
        var arrived = false
        motion.animate(window, to: target, duration: 5, dampingRatio: 1) { arrived = true }
        XCTAssertTrue(motion.isAnimating)
        motion.interruptForDrag(window)
        XCTAssertFalse(motion.isAnimating)
        XCTAssertEqual(window.frame.size, target.size)
        XCTAssertTrue(arrived)
    }

    func testDragStopsARunningMove() {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 64, height: 64))
        let motion = BubbleMotion()
        motion.animate(window, to: CGRect(x: 300, y: 0, width: 64, height: 64), duration: 5, dampingRatio: 1)
        XCTAssertTrue(motion.isAnimating)
        motion.interruptForDrag(window)
        XCTAssertFalse(motion.isAnimating)
        XCTAssertEqual(window.frame.size, CGSize(width: 64, height: 64))
    }
}

@MainActor
final class EntranceAnimatorTests: XCTestCase {
    func testSlidesInFromTheLeftEdgeForALeftBubble() {
        let frame = CGRect(x: 16, y: 80, width: 64, height: 64)
        XCTAssertLessThan(EntranceAnimator.slideStartX(for: frame, screenWidth: 390) + frame.width, 0)
    }

    func testSlidesInFromTheRightEdgeForARightBubble() {
        let frame = CGRect(x: 310, y: 80, width: 64, height: 64)
        XCTAssertGreaterThan(EntranceAnimator.slideStartX(for: frame, screenWidth: 390), 390)
    }
}

final class BubbleSemanticsTests: XCTestCase {
    func testDefaultsMatchTheBuiltInText() {
        let semantics = BubbleSemantics()
        XCTAssertEqual(semantics.label, "Chat bubble")
        XCTAssertNil(semantics.hint)
        XCTAssertEqual(semantics.badge(count: 4), "4 notifications")
        XCTAssertEqual(semantics.toggleAction(expanded: false), "Expand chat")
        XCTAssertEqual(semantics.toggleAction(expanded: true), "Collapse chat")
        XCTAssertEqual(semantics.closeAction, "Close chat bubble")
        XCTAssertNil(semantics.announcement(expanded: true))
        XCTAssertNil(semantics.announcement(expanded: false))
    }

    func testAnEmptyMessageKeepsTheDefaults() {
        XCTAssertEqual(BubbleSemantics(ChatHeadSemanticsMessage()), BubbleSemantics())
    }

    func testTheAppsTextReplacesEachDefault() {
        let semantics = BubbleSemantics(
            ChatHeadSemanticsMessage(
                label: "Support",
                hint: "Opens the chat",
                badge: "{count} unread",
                expandAction: "Open",
                collapseAction: "Shrink",
                closeAction: "Dismiss",
                expandedAnnouncement: "Opened",
                collapsedAnnouncement: "Shrunk",
            )
        )
        XCTAssertEqual(semantics.label, "Support")
        XCTAssertEqual(semantics.hint, "Opens the chat")
        XCTAssertEqual(semantics.badge(count: 2), "2 unread")
        XCTAssertEqual(semantics.toggleAction(expanded: false), "Open")
        XCTAssertEqual(semantics.toggleAction(expanded: true), "Shrink")
        XCTAssertEqual(semantics.closeAction, "Dismiss")
        XCTAssertEqual(semantics.announcement(expanded: true), "Opened")
        XCTAssertEqual(semantics.announcement(expanded: false), "Shrunk")
    }

    func testReplacesEveryPlaceholderAndKeepsTextWithoutOne() {
        XCTAssertEqual(BubbleSemantics(ChatHeadSemanticsMessage(badge: "{count} of {count}")).badge(count: 7), "7 of 7")
        XCTAssertEqual(BubbleSemantics(ChatHeadSemanticsMessage(badge: "New messages")).badge(count: 7), "New messages")
    }
}

@MainActor
final class BubbleAccessibilityTests: XCTestCase {
    func testDescribesTheBubbleWithTheLabelAndHint() {
        let window = BubbleWindow(frame: CGRect(x: 0, y: 0, width: 64, height: 64))
        window.describeAsBubble(BubbleSemantics(ChatHeadSemanticsMessage(label: "Support", hint: "Opens the chat")))
        XCTAssertTrue(window.isAccessibilityElement)
        XCTAssertEqual(window.accessibilityLabel, "Support")
        XCTAssertEqual(window.accessibilityHint, "Opens the chat")
        XCTAssertEqual(window.accessibilityTraits, .button)
        window.describeAsBubble(BubbleSemantics())
        XCTAssertEqual(window.accessibilityLabel, "Chat bubble")
        XCTAssertNil(window.accessibilityHint)
    }

    func testNamesTheActionsForTheStateAndRunsThem() {
        let window = BubbleWindow(frame: CGRect(x: 0, y: 0, width: 64, height: 64))
        var performed: [String] = []
        window.setBubbleActions(
            BubbleSemantics(),
            expanded: false,
            toggle: { performed.append("toggle") },
            close: { performed.append("close") },
        )
        let collapsed = window.accessibilityCustomActions ?? []
        XCTAssertEqual(collapsed.map(\.name), ["Expand chat", "Close chat bubble"])
        for action in collapsed {
            XCTAssertEqual(action.actionHandler?(action), true)
        }
        XCTAssertEqual(performed, ["toggle", "close"])
        window.setBubbleActions(BubbleSemantics(), expanded: true, toggle: {}, close: {})
        XCTAssertEqual(window.accessibilityCustomActions?.map(\.name), ["Collapse chat", "Close chat bubble"])
    }
}

@MainActor
final class OverlayEscapeTests: XCTestCase {
    private func collapses(after reply: Any?) -> Bool {
        var collapsed = false
        OverlayEscape.handle(popRoute: { done in done(reply) }, collapse: { collapsed = true })
        return collapsed
    }

    func testAPoppedRouteKeepsThePanelOpen() {
        XCTAssertFalse(collapses(after: true))
    }

    func testNothingToPopCollapses() {
        XCTAssertTrue(collapses(after: false))
        XCTAssertTrue(collapses(after: nil))
    }

    func testAMissingHandlerOrAnErrorCollapses() {
        XCTAssertTrue(collapses(after: FlutterMethodNotImplemented))
        XCTAssertTrue(collapses(after: FlutterError(code: "x", message: nil, details: nil)))
    }
}

@MainActor
final class OverlayViewControllerTests: XCTestCase {
    private var engine: FlutterEngine?

    override func tearDown() {
        engine?.destroyContext()
        engine = nil
        super.tearDown()
    }

    private func controller() -> OverlayViewController {
        let engine = FlutterEngine(name: "escape-test", project: nil)
        XCTAssertTrue(engine.run())
        self.engine = engine
        return OverlayViewController(engine: engine, nibName: nil, bundle: nil)
    }

    func testEscapeOnTheExpandedPanelWithNoRouteToPopCollapses() {
        let controller = controller()
        let collapsed = expectation(description: "collapsed")
        controller.isExpanded = { true }
        controller.collapse = { collapsed.fulfill() }
        XCTAssertTrue(controller.accessibilityPerformEscape())
        wait(for: [collapsed], timeout: 15)
    }

    func testEscapeOnTheCollapsedBubbleIsLeftToFlutter() {
        let controller = controller()
        let collapsed = expectation(description: "collapsed")
        collapsed.isInverted = true
        controller.collapse = { collapsed.fulfill() }
        _ = controller.accessibilityPerformEscape()
        wait(for: [collapsed], timeout: 2)
    }
}
