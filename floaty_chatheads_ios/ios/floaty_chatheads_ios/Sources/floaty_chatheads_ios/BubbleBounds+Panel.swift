import CoreGraphics

/// Layout of the expanded panel inside the allowed area.
extension BubbleBounds {

    /// [frame] shrunk to fit the area and moved inside it.
    func clampedPanel(_ frame: CGRect) -> CGRect {
        let width = min(frame.width, area.width)
        let height = min(frame.height, area.height)
        return CGRect(
            x: Self.clamp(frame.minX, extent: width, start: area.minX, span: area.width),
            y: Self.clamp(frame.minY, extent: height, start: area.minY, span: area.height),
            width: width,
            height: height
        )
    }

    /// Whether a panel [height] points tall fits under [bubble] with
    /// [gap] points between them.
    func fitsBelow(bubble: CGRect, height: CGFloat, gap: CGFloat) -> Bool {
        return bubble.maxY + gap + height <= area.maxY
    }

    /// Panel of [content] size glued to [bubble], right edges aligned,
    /// above or below it with [gap] points between them, and clamped to
    /// the area.
    func panelFrame(bubble: CGRect, content: CGSize, above: Bool, gap: CGFloat) -> CGRect {
        let y = above ? bubble.minY - gap - content.height : bubble.maxY + gap
        return clampedPanel(CGRect(x: bubble.maxX - content.width, y: y, width: content.width, height: content.height))
    }
}
