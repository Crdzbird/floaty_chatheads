import UIKit

/// Pure geometry for where the collapsed bubble may rest.
///
/// The allowed [area] is the scene's [container] inset by the host
/// window's safe area. Vertically the bubble always stays inside it.
/// Horizontally it snaps to an edge of the area offset by the snap
/// margin, so a negative margin lets it overhang that edge by design.
struct BubbleBounds: Equatable, Sendable {

    /// Scene bounds in the overlay's coordinate space.
    let container: CGRect

    /// Part of [container] left once the safe area insets are taken out.
    let area: CGRect

    /// Vertical start position of a bubble with no saved position.
    static let defaultTop: CGFloat = 80

    init(container: CGRect, insets: UIEdgeInsets) {
        self.container = container
        area = CGRect(
            x: container.minX + insets.left,
            y: container.minY + insets.top,
            width: max(container.width - insets.left - insets.right, 0),
            height: max(container.height - insets.top - insets.bottom, 0)
        )
    }

    /// Clamps a leading [value] of an item [extent] long so it stays in
    /// `[start, start + span]`, pinning to the start when it cannot fit.
    static func clamp(_ value: CGFloat, extent: CGFloat, start: CGFloat, span: CGFloat) -> CGFloat {
        return min(max(value, start), max(start + span - extent, start))
    }

    /// [origin] of an item of [size] snapped to [edge] with [margin], and
    /// clamped to the area on the top and bottom.
    func snapped(_ origin: CGPoint, size: CGSize, edge: SnapEdgeMessage, margin: CGFloat) -> CGPoint {
        let y = Self.clamp(origin.y, extent: size.height, start: area.minY, span: area.height)
        let left = area.minX + margin
        let right = area.maxX - size.width - margin
        switch edge {
        case .left:
            return CGPoint(x: left, y: y)
        case .right:
            return CGPoint(x: right, y: y)
        case .both:
            return CGPoint(x: origin.x + size.width / 2 < area.midX ? left : right, y: y)
        case .none:
            return CGPoint(x: Self.clamp(origin.x, extent: size.width, start: area.minX, span: area.width), y: y)
        }
    }

    /// Start position of a bubble of [size] when none was saved: the
    /// right edge, [defaultTop] points down, clamped to the area.
    func defaultOrigin(size: CGSize, margin: CGFloat) -> CGPoint {
        return snapped(
            CGPoint(x: area.maxX - size.width - margin, y: Self.defaultTop),
            size: size,
            edge: .right,
            margin: margin
        )
    }

    /// Start position for a [saved] origin that may come from another
    /// orientation or device size. It is snapped and clamped like a
    /// dropped bubble, and the default is used when it is missing or not
    /// a finite point.
    func restored(_ saved: CGPoint?, size: CGSize, edge: SnapEdgeMessage, margin: CGFloat) -> CGPoint {
        guard let saved, saved.x.isFinite, saved.y.isFinite else {
            return defaultOrigin(size: size, margin: margin)
        }
        return snapped(saved, size: size, edge: edge, margin: margin)
    }

    /// Carries [origin] of an item of [size] from [old] to these bounds,
    /// keeping its relative position along both axes so a bubble on the
    /// right edge stays on the right edge after a rotation or resize.
    func rehomed(_ origin: CGPoint, size: CGSize, from old: BubbleBounds) -> CGPoint {
        return CGPoint(
            x: Self.map(origin.x, extent: size.width, from: (old.area.minX, old.area.width), to: (area.minX, area.width)),
            y: Self.map(origin.y, extent: size.height, from: (old.area.minY, old.area.height), to: (area.minY, area.height))
        )
    }

    /// Maps [value] from one `(start, span)` range to another by the
    /// fraction of the travel left over once [extent] is taken out.
    static func map(
        _ value: CGFloat,
        extent: CGFloat,
        from old: (start: CGFloat, span: CGFloat),
        to new: (start: CGFloat, span: CGFloat)
    ) -> CGFloat {
        let oldTravel = old.span - extent
        guard oldTravel > 0 else { return new.start }
        let fraction = (value - old.start) / oldTravel
        return new.start + fraction * max(new.span - extent, 0)
    }
}
