import CoreGraphics

/// Pure layout of the overlay: where the bubble starts and rests, where
/// the expanded panel opens, and where both go after a drag or a scene
/// resize. Every method works inside the [BubbleBounds] it is given.
struct PanelGeometry: Equatable, Sendable {

    /// Size of the collapsed bubble.
    static let bubbleSize = CGSize(width: 64, height: 64)

    /// Space between the bubble and the expanded panel.
    static let gap: CGFloat = 8

    /// Edge the bubble snaps to after a drag.
    var snapEdge: SnapEdgeMessage = .both

    /// Distance from the snap edge; negative values overhang it.
    var snapMargin: CGFloat = 16

    /// Side of the bubble the panel opens on, as configured.
    var preferredAnchor: PanelAnchorMessage = .below

    /// Frame of the bubble resting at [origin].
    func bubbleFrame(at origin: CGPoint) -> CGRect {
        return CGRect(origin: origin, size: Self.bubbleSize)
    }

    /// Start origin of the bubble: the [saved] one snapped and clamped
    /// into [bounds], or the default when it is missing or not finite.
    func startOrigin(saved: CGPoint?, in bounds: BubbleBounds) -> CGPoint {
        return bounds.restored(saved, size: Self.bubbleSize, edge: snapEdge, margin: snapMargin)
    }

    /// Anchor for one expand: AUTO picks below when a panel of [content]
    /// fits under [bubble], otherwise above.
    func resolvedAnchor(bubble: CGRect, content: CGSize, in bounds: BubbleBounds) -> PanelAnchorMessage {
        guard preferredAnchor == .auto else { return preferredAnchor }
        let fitsBelow = bounds.fitsBelow(bubble: bubble, height: content.height, gap: Self.gap)
        return fitsBelow ? .below : .above
    }

    /// Panel of [content] size glued to [bubble] on the [anchor] side and
    /// clamped to the safe area.
    func panelFrame(
        bubble: CGRect,
        content: CGSize,
        anchor: PanelAnchorMessage,
        in bounds: BubbleBounds
    ) -> CGRect {
        return bounds.panelFrame(bubble: bubble, content: content, above: anchor == .above, gap: Self.gap)
    }

    /// Expanded [frame] resized to [content]. A panel above the bubble
    /// grows upwards so its bottom edge stays next to the bubble.
    func resizedPanel(
        _ frame: CGRect,
        content: CGSize,
        anchor: PanelAnchorMessage,
        in bounds: BubbleBounds
    ) -> CGRect {
        var resized = frame
        if anchor == .above {
            resized.origin.y += frame.height - content.height
        }
        resized.size = content
        return bounds.clampedPanel(resized)
    }

    /// Resting origin of an item of [size] dropped at [origin]. With a
    /// snap edge the item first coasts by [coast], the distance a fling
    /// would travel.
    func snapTarget(_ origin: CGPoint, size: CGSize, coast: CGVector, in bounds: BubbleBounds) -> CGPoint {
        var projected = origin
        if snapEdge != .none {
            projected.x += coast.dx
            projected.y += coast.dy
        }
        return bounds.snapped(projected, size: size, edge: snapEdge, margin: snapMargin)
    }

    /// Bubble [origin] carried from [old] to [new] bounds and snapped to
    /// its edge there.
    func rehomedBubble(_ origin: CGPoint, from old: BubbleBounds, to new: BubbleBounds) -> CGPoint {
        let moved = new.rehomed(origin, size: Self.bubbleSize, from: old)
        return new.snapped(moved, size: Self.bubbleSize, edge: snapEdge, margin: snapMargin)
    }

    /// Expanded [frame] with no bubble spot to return to, carried from
    /// [old] to [new] bounds and resized to [content].
    func rehomedPanel(_ frame: CGRect, content: CGSize, from old: BubbleBounds, to new: BubbleBounds) -> CGRect {
        let origin = new.rehomed(frame.origin, size: frame.size, from: old)
        return new.clampedPanel(CGRect(origin: origin, size: content))
    }
}
