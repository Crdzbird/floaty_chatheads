import UIKit
import XCTest

@testable import floaty_chatheads_ios

final class PanelGeometryTests: XCTestCase {
    private let portrait = BubbleBounds(
        container: CGRect(x: 0, y: 0, width: 402, height: 874),
        insets: UIEdgeInsets(top: 62, left: 0, bottom: 34, right: 0)
    )

    private let landscape = BubbleBounds(
        container: CGRect(x: 0, y: 0, width: 874, height: 402),
        insets: UIEdgeInsets(top: 0, left: 62, bottom: 21, right: 62)
    )

    private let content = CGSize(width: 300, height: 400)

    func testTheBubbleFrameHasTheBubbleSize() {
        let frame = PanelGeometry().bubbleFrame(at: CGPoint(x: 10, y: 20))
        XCTAssertEqual(frame, CGRect(x: 10, y: 20, width: 64, height: 64))
    }

    func testTheStartOriginBringsASavedOriginInsideTheBounds() {
        let geometry = PanelGeometry(snapEdge: .both, snapMargin: 16, preferredAnchor: .below)
        XCTAssertEqual(geometry.startOrigin(saved: nil, in: portrait), CGPoint(x: 322, y: 80))
        XCTAssertEqual(geometry.startOrigin(saved: CGPoint(x: 732, y: 317), in: portrait), CGPoint(x: 322, y: 317))
        let broken = CGPoint(x: CGFloat.nan, y: 100)
        XCTAssertEqual(geometry.startOrigin(saved: broken, in: portrait), CGPoint(x: 322, y: 80))
    }

    func testAutoOpensBelowWhenThePanelFitsAndAboveOtherwise() {
        let geometry = PanelGeometry(snapEdge: .both, snapMargin: 16, preferredAnchor: .auto)
        let high = CGRect(x: 322, y: 80, width: 64, height: 64)
        let low = CGRect(x: 322, y: 700, width: 64, height: 64)
        XCTAssertEqual(geometry.resolvedAnchor(bubble: high, content: content, in: portrait), .below)
        XCTAssertEqual(geometry.resolvedAnchor(bubble: low, content: content, in: portrait), .above)
    }

    func testAFixedAnchorIsKeptEvenWhenThePanelDoesNotFit() {
        let low = CGRect(x: 322, y: 700, width: 64, height: 64)
        let below = PanelGeometry(snapEdge: .both, snapMargin: 16, preferredAnchor: .below)
        XCTAssertEqual(below.resolvedAnchor(bubble: low, content: content, in: portrait), .below)
        let high = CGRect(x: 322, y: 80, width: 64, height: 64)
        let above = PanelGeometry(snapEdge: .both, snapMargin: 16, preferredAnchor: .above)
        XCTAssertEqual(above.resolvedAnchor(bubble: high, content: content, in: portrait), .above)
    }

    func testThePanelOpensOnTheResolvedSide() {
        let geometry = PanelGeometry()
        let bubble = CGRect(x: 348, y: 700, width: 64, height: 64)
        let above = geometry.panelFrame(bubble: bubble, content: content, anchor: .above, in: portrait)
        XCTAssertEqual(above, CGRect(x: 102, y: 292, width: 300, height: 400))
        let high = CGRect(x: 348, y: 80, width: 64, height: 64)
        let below = geometry.panelFrame(bubble: high, content: content, anchor: .below, in: portrait)
        XCTAssertEqual(below, CGRect(x: 102, y: 152, width: 300, height: 400))
    }

    func testAPanelAboveTheBubbleKeepsItsBottomEdgeWhenResized() {
        let frame = CGRect(x: 102, y: 292, width: 300, height: 400)
        let smaller = CGSize(width: 300, height: 200)
        let resized = PanelGeometry().resizedPanel(frame, content: smaller, anchor: .above, in: portrait)
        XCTAssertEqual(resized, CGRect(x: 102, y: 492, width: 300, height: 200))
    }

    func testAPanelBelowTheBubbleKeepsItsTopEdgeAndStaysInTheSafeArea() {
        let frame = CGRect(x: 102, y: 152, width: 300, height: 400)
        let geometry = PanelGeometry()
        let smaller = geometry.resizedPanel(frame, content: CGSize(width: 300, height: 200), anchor: .below, in: portrait)
        XCTAssertEqual(smaller, CGRect(x: 102, y: 152, width: 300, height: 200))
        let huge = geometry.resizedPanel(frame, content: CGSize(width: 300, height: 1000), anchor: .below, in: portrait)
        XCTAssertEqual(huge, CGRect(x: 102, y: 62, width: 300, height: 778))
    }

    func testAFlingCoastsToTheFarEdgeBeforeSnapping() {
        let geometry = PanelGeometry(snapEdge: .both, snapMargin: 16, preferredAnchor: .below)
        let origin = CGPoint(x: 300, y: 200)
        let resting = geometry.snapTarget(origin, size: PanelGeometry.bubbleSize, coast: .zero, in: portrait)
        XCTAssertEqual(resting, CGPoint(x: 322, y: 200))
        let flung = CGVector(dx: -400, dy: 0)
        let coasted = geometry.snapTarget(origin, size: PanelGeometry.bubbleSize, coast: flung, in: portrait)
        XCTAssertEqual(coasted, CGPoint(x: 16, y: 200))
    }

    func testWithoutASnapEdgeTheBubbleStaysWhereItIsDropped() {
        let geometry = PanelGeometry(snapEdge: .none, snapMargin: 16, preferredAnchor: .below)
        let flung = CGVector(dx: -400, dy: 300)
        let origin = geometry.snapTarget(CGPoint(x: 100, y: 200), size: PanelGeometry.bubbleSize, coast: flung, in: portrait)
        XCTAssertEqual(origin, CGPoint(x: 100, y: 200))
    }

    func testARotatedBubbleKeepsItsEdgeAndRelativeHeight() {
        let geometry = PanelGeometry(snapEdge: .both, snapMargin: 16, preferredAnchor: .below)
        let rightInPortrait = CGPoint(x: 322, y: 62 + (778 - 64) / 2)
        let moved = geometry.rehomedBubble(rightInPortrait, from: portrait, to: landscape)
        XCTAssertEqual(moved.x, 874 - 62 - 64 - 16)
        XCTAssertEqual(moved.y, (381 - 64) / 2, accuracy: 0.5)
    }

    func testARotatedPanelTakesItsContentSizeAndStaysInTheSafeArea() {
        let frame = CGRect(x: 102, y: 152, width: 300, height: 400)
        let moved = PanelGeometry().rehomedPanel(frame, content: content, from: portrait, to: landscape)
        XCTAssertEqual(moved, CGRect(x: 512, y: 0, width: 300, height: 381))
        XCTAssertTrue(landscape.area.contains(moved))
    }
}
