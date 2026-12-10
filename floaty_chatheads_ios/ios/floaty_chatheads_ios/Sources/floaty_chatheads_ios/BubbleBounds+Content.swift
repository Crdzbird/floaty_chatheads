import CoreGraphics

/// Panel sizes requested from Dart.
extension BubbleBounds {

    /// Dart size value that asks for half of the available area.
    static let halfScreen: Int64 = -2

    /// Panel size for the Dart values [width] and [height]: nil keeps the
    /// matching side of [fallback], [halfScreen] is half of the area, any
    /// other value of 0 or less fills the area, and a positive value is in
    /// points.
    func contentSize(width: Int64?, height: Int64?, fallback: CGSize) -> CGSize {
        return CGSize(
            width: Self.side(width, span: area.width, fallback: fallback.width),
            height: Self.side(height, span: area.height, fallback: fallback.height)
        )
    }

    private static func side(_ value: Int64?, span: CGFloat, fallback: CGFloat) -> CGFloat {
        guard let value else { return fallback }
        if value == halfScreen { return span / 2 }
        if value <= 0 { return span }
        return CGFloat(value)
    }
}
