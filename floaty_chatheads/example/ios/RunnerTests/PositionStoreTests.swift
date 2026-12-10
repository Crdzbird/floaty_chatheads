import UIKit
import XCTest

@testable import floaty_chatheads_ios

@MainActor
final class InMemoryPositionStore: PositionStore {
    private(set) var origin: CGPoint?

    init(origin: CGPoint? = nil) {
        self.origin = origin
    }

    func load() -> CGPoint? {
        return origin
    }

    func save(_ origin: CGPoint) {
        self.origin = origin
    }
}

@MainActor
final class PositionStoreTests: XCTestCase {
    private var suiteName = ""
    private var defaults = UserDefaults.standard

    override func setUp() async throws {
        suiteName = "floaty_chatheads_tests_\(UUID().uuidString)"
        defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
    }

    override func tearDown() async throws {
        defaults.removePersistentDomain(forName: suiteName)
    }

    func testNothingIsLoadedBeforeASave() {
        XCTAssertNil(UserDefaultsPositionStore(defaults: defaults).load())
    }

    func testASavedOriginIsLoadedBack() {
        let store = UserDefaultsPositionStore(defaults: defaults)
        store.save(CGPoint(x: 322.5, y: 140))
        XCTAssertEqual(UserDefaultsPositionStore(defaults: defaults).load(), CGPoint(x: 322.5, y: 140))
    }

    func testTheKeysOfEarlierReleasesAreKept() {
        UserDefaultsPositionStore(defaults: defaults).save(CGPoint(x: 16, y: 80))
        XCTAssertEqual(defaults.double(forKey: "floaty_chatheads_x"), 16)
        XCTAssertEqual(defaults.double(forKey: "floaty_chatheads_y"), 80)
    }

    func testAHalfWrittenOrForeignValueLoadsNothing() {
        defaults.set(16.0, forKey: UserDefaultsPositionStore.xKey)
        XCTAssertNil(UserDefaultsPositionStore(defaults: defaults).load())
        defaults.set("80", forKey: UserDefaultsPositionStore.yKey)
        XCTAssertNil(UserDefaultsPositionStore(defaults: defaults).load())
    }

    func testTheInMemoryStoreKeepsTheLastSave() {
        let store = InMemoryPositionStore()
        XCTAssertNil(store.load())
        store.save(CGPoint(x: 1, y: 2))
        store.save(CGPoint(x: 3, y: 4))
        XCTAssertEqual(store.load(), CGPoint(x: 3, y: 4))
    }

    func testAStoredOriginFromALargerScreenIsValidatedAgainstTheBounds() {
        let bounds = BubbleBounds(
            container: CGRect(x: 0, y: 0, width: 402, height: 874),
            insets: UIEdgeInsets(top: 62, left: 0, bottom: 34, right: 0)
        )
        let store = InMemoryPositionStore(origin: CGPoint(x: 3000, y: 3000))
        let geometry = PanelGeometry(snapEdge: .none, snapMargin: 16, preferredAnchor: .below)
        let origin = geometry.startOrigin(saved: store.load(), in: bounds)
        XCTAssertTrue(bounds.area.contains(geometry.bubbleFrame(at: origin)))
    }
}
