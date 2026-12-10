import CoreGraphics

/// Receives what the user does with the overlay window, so the window
/// code does not depend on the channel that reports it to Dart.
@MainActor
protocol OverlayEventSink: AnyObject {
    func overlayTapped()
    func overlayExpanded()
    func overlayCollapsed()
    func overlayDragStarted(at origin: CGPoint)
    func overlayDragEnded(at origin: CGPoint)
}
