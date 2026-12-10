import UIKit
import XCTest

@testable import floaty_chatheads_ios

final class ColorDecodingTests: XCTestCase {
    func testDecodesEveryChannel() {
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        UIColor(argb: 0x80FF_4000).getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        XCTAssertEqual(alpha, 128.0 / 255.0, accuracy: 0.001)
        XCTAssertEqual(red, 1, accuracy: 0.001)
        XCTAssertEqual(green, 64.0 / 255.0, accuracy: 0.001)
        XCTAssertEqual(blue, 0, accuracy: 0.001)
    }
}
