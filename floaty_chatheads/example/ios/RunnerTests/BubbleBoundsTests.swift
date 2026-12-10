import UIKit
import XCTest

@testable import floaty_chatheads_ios

final class BubbleBoundsTests: XCTestCase {
    private let bubble = CGSize(width: 64, height: 64)

    private let portrait = BubbleBounds(
        container: CGRect(x: 0, y: 0, width: 402, height: 874),
        insets: UIEdgeInsets(top: 62, left: 0, bottom: 34, right: 0)
    )

    private let landscape = BubbleBounds(
        container: CGRect(x: 0, y: 0, width: 874, height: 402),
        insets: UIEdgeInsets(top: 0, left: 62, bottom: 21, right: 62)
    )

    func testTheAreaLeavesOutTheSafeAreaInsets() {
        XCTAssertEqual(portrait.area, CGRect(x: 0, y: 62, width: 402, height: 778))
        XCTAssertEqual(landscape.area, CGRect(x: 62, y: 0, width: 750, height: 381))
    }

    func testANegativeMarginOverhangsTheEdge() {
        let right = portrait.snapped(CGPoint(x: 300, y: 200), size: bubble, edge: .right, margin: -10)
        XCTAssertEqual(right, CGPoint(x: 348, y: 200))
        let left = portrait.snapped(CGPoint(x: 300, y: 200), size: bubble, edge: .left, margin: -10)
        XCTAssertEqual(left, CGPoint(x: -10, y: 200))
    }

    func testBothEdgesPickTheNearerSide() {
        let nearLeft = portrait.snapped(CGPoint(x: 120, y: 200), size: bubble, edge: .both, margin: 16)
        XCTAssertEqual(nearLeft.x, 16)
        let nearRight = portrait.snapped(CGPoint(x: 200, y: 200), size: bubble, edge: .both, margin: 16)
        XCTAssertEqual(nearRight.x, 402 - 64 - 16)
    }

    func testLandscapeSnapsToTheSafeAreaEdges() {
        let left = landscape.snapped(CGPoint(x: 0, y: 100), size: bubble, edge: .both, margin: 16)
        XCTAssertEqual(left.x, 62 + 16)
        let right = landscape.snapped(CGPoint(x: 800, y: 100), size: bubble, edge: .both, margin: 16)
        XCTAssertEqual(right.x, 874 - 62 - 64 - 16)
    }

    func testNoEdgeClampsInsideTheArea() {
        let origin = landscape.snapped(CGPoint(x: 900, y: 50), size: bubble, edge: .none, margin: -10)
        XCTAssertEqual(origin, CGPoint(x: 874 - 62 - 64, y: 50))
    }

    func testTheTopAndBottomClampToTheSafeArea() {
        let high = portrait.snapped(CGPoint(x: 0, y: -40), size: bubble, edge: .left, margin: -10)
        XCTAssertEqual(high.y, 62)
        let low = portrait.snapped(CGPoint(x: 0, y: 900), size: bubble, edge: .left, margin: -10)
        XCTAssertEqual(low.y, 874 - 34 - 64)
    }

    func testTheDefaultStartsOnTheRightEdge() {
        XCTAssertEqual(portrait.defaultOrigin(size: bubble, margin: 16), CGPoint(x: 322, y: 80))
        XCTAssertEqual(landscape.defaultOrigin(size: bubble, margin: 16), CGPoint(x: 732, y: 80))
    }

    func testAMissingOrBrokenSavedOriginFallsBackToTheDefault() {
        let fallback = portrait.defaultOrigin(size: bubble, margin: 16)
        XCTAssertEqual(portrait.restored(nil, size: bubble, edge: .both, margin: 16), fallback)
        let broken = CGPoint(x: CGFloat.nan, y: 100)
        XCTAssertEqual(portrait.restored(broken, size: bubble, edge: .both, margin: 16), fallback)
        let infinite = CGPoint(x: 10, y: CGFloat.infinity)
        XCTAssertEqual(portrait.restored(infinite, size: bubble, edge: .both, margin: 16), fallback)
    }

    func testAnOriginSavedInLandscapeIsBroughtOnScreenInPortrait() {
        let saved = CGPoint(x: 732, y: 317)
        let origin = portrait.restored(saved, size: bubble, edge: .both, margin: 16)
        XCTAssertEqual(origin, CGPoint(x: 322, y: 317))
        let farAway = portrait.restored(CGPoint(x: 3000, y: 3000), size: bubble, edge: .none, margin: 16)
        XCTAssertTrue(portrait.area.contains(CGRect(origin: farAway, size: bubble)))
    }

    func testRehomingKeepsTheEdgeAndTheRelativeHeight() {
        let rightInPortrait = CGPoint(x: 348, y: 62 + (778 - 64) / 2)
        let moved = landscape.rehomed(rightInPortrait, size: bubble, from: portrait)
        let snapped = landscape.snapped(moved, size: bubble, edge: .both, margin: -10)
        XCTAssertEqual(snapped.x, 874 - 62 - 64 + 10)
        XCTAssertEqual(snapped.y, (381 - 64) / 2, accuracy: 0.5)
    }

    func testRehomingBackRestoresTheOriginalSpot() {
        let start = CGPoint(x: -10, y: 300)
        let there = landscape.rehomed(start, size: bubble, from: portrait)
        let back = portrait.rehomed(there, size: bubble, from: landscape)
        XCTAssertEqual(back.x, start.x, accuracy: 0.001)
        XCTAssertEqual(back.y, start.y, accuracy: 0.001)
    }

    func testMappingFromATooSmallRangePinsToTheStart() {
        XCTAssertEqual(BubbleBounds.map(50, extent: 64, from: (0, 40), to: (10, 400)), 10)
    }

    func testOversizedInsetsLeaveAnEmptyAreaThatPinsToItsStart() {
        let squeezed = BubbleBounds(
            container: CGRect(x: 0, y: 0, width: 100, height: 100),
            insets: UIEdgeInsets(top: 80, left: 0, bottom: 80, right: 0)
        )
        XCTAssertFalse(squeezed.area.isNull)
        let origin = squeezed.snapped(CGPoint(x: 0, y: 500), size: bubble, edge: .none, margin: 0)
        XCTAssertEqual(origin.y, squeezed.area.minY)
    }
}

final class BubbleBoundsPanelTests: XCTestCase {
    private let portrait = BubbleBounds(
        container: CGRect(x: 0, y: 0, width: 402, height: 874),
        insets: UIEdgeInsets(top: 62, left: 0, bottom: 34, right: 0)
    )

    private let landscape = BubbleBounds(
        container: CGRect(x: 0, y: 0, width: 874, height: 402),
        insets: UIEdgeInsets(top: 0, left: 62, bottom: 21, right: 62)
    )

    private let content = CGSize(width: 300, height: 400)

    func testThePanelHangsBelowTheBubbleWithRightEdgesAligned() {
        let bubble = CGRect(x: 348, y: 80, width: 64, height: 64)
        let frame = portrait.panelFrame(bubble: bubble, content: content, above: false, gap: 8)
        XCTAssertEqual(frame, CGRect(x: 102, y: 152, width: 300, height: 400))
    }

    func testThePanelSitsAboveTheBubbleWhenAsked() {
        let bubble = CGRect(x: 348, y: 700, width: 64, height: 64)
        let frame = portrait.panelFrame(bubble: bubble, content: content, above: true, gap: 8)
        XCTAssertEqual(frame, CGRect(x: 102, y: 292, width: 300, height: 400))
    }

    func testThePanelNeverCrossesTheSafeArea() {
        let bubble = CGRect(x: -10, y: 62, width: 64, height: 64)
        let frame = portrait.panelFrame(bubble: bubble, content: content, above: true, gap: 8)
        XCTAssertEqual(frame.minX, 0)
        XCTAssertEqual(frame.minY, 62)
        XCTAssertTrue(portrait.area.contains(frame))
    }

    func testAPanelTallerThanTheAreaShrinksToFit() {
        let frame = landscape.clampedPanel(CGRect(x: 600, y: 100, width: 300, height: 400))
        XCTAssertEqual(frame, CGRect(x: 512, y: 0, width: 300, height: 381))
    }

    func testFitsBelowMeasuresAgainstTheSafeBottom() {
        let bubble = CGRect(x: 348, y: 400, width: 64, height: 64)
        XCTAssertTrue(portrait.fitsBelow(bubble: bubble, height: 368, gap: 8))
        XCTAssertFalse(portrait.fitsBelow(bubble: bubble, height: 369, gap: 8))
    }

    func testContentSizeMapsDartPresets() {
        let bounds = BubbleBounds(container: CGRect(x: 0, y: 0, width: 400, height: 800), insets: .zero)
        let fallback = CGSize(width: 300, height: 400)
        XCTAssertEqual(bounds.contentSize(width: nil, height: nil, fallback: fallback), fallback)
        XCTAssertEqual(bounds.contentSize(width: -1, height: -2, fallback: fallback), CGSize(width: 400, height: 400))
        XCTAssertEqual(bounds.contentSize(width: 0, height: 250, fallback: fallback), CGSize(width: 400, height: 250))
    }
}
