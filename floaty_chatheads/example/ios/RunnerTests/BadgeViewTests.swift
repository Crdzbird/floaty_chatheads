import UIKit
import XCTest

@testable import floaty_chatheads_ios

@MainActor
final class BadgeViewTests: XCTestCase {
    private func label(in window: UIWindow) -> UILabel? {
        window.subviews.compactMap { $0 as? UILabel }.first
    }

    func testHiddenUntilACountIsSet() {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 64, height: 64))
        let badge = BadgeView()
        badge.install(on: window)
        XCTAssertEqual(label(in: window)?.isHidden, true)
        badge.setCount(3)
        XCTAssertEqual(label(in: window)?.isHidden, false)
        XCTAssertEqual(label(in: window)?.text, "3")
        badge.setCount(0)
        XCTAssertEqual(label(in: window)?.isHidden, true)
    }

    func testCapsLargeCounts() {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 64, height: 64))
        let badge = BadgeView()
        badge.install(on: window)
        badge.setCount(150)
        XCTAssertEqual(label(in: window)?.text, "99+")
        XCTAssertEqual(badge.count, 150)
    }

    func testRemoveDetachesTheLabel() {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 64, height: 64))
        let badge = BadgeView()
        badge.install(on: window)
        badge.remove()
        XCTAssertNil(label(in: window))
    }
}
