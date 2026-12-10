import CoreGraphics
import Foundation

/// Keeps the bubble origin across shows when `persistPosition` is on.
@MainActor
protocol PositionStore: AnyObject {

    /// The saved origin, or `nil` when none was saved.
    func load() -> CGPoint?

    /// Saves [origin] for the next show.
    func save(_ origin: CGPoint)
}

/// Position store backed by user defaults.
@MainActor
final class UserDefaultsPositionStore: PositionStore {

    static let xKey = "floaty_chatheads_x"
    static let yKey = "floaty_chatheads_y"

    private let defaults: UserDefaults

    init(defaults: UserDefaults) {
        self.defaults = defaults
    }

    func load() -> CGPoint? {
        guard let x = defaults.object(forKey: Self.xKey) as? Double,
              let y = defaults.object(forKey: Self.yKey) as? Double else { return nil }
        return CGPoint(x: x, y: y)
    }

    func save(_ origin: CGPoint) {
        defaults.set(origin.x, forKey: Self.xKey)
        defaults.set(origin.y, forKey: Self.yKey)
    }
}
