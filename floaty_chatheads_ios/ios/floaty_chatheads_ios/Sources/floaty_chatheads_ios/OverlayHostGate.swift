@preconcurrency import Flutter
import Foundation

/// Answers overlay host calls of one overlay engine. Calls that change the
/// overlay reach the plugin only while that engine backs the overlay that
/// is showing, so a prewarmed or kept warm engine cannot resize, close or
/// badge another overlay.
@MainActor
final class OverlayHostGate: @preconcurrency FloatyOverlayHostApi {

    private weak var plugin: FloatyChatheadsPlugin?
    private weak var engine: FlutterEngine?

    init(plugin: FloatyChatheadsPlugin, engine: FlutterEngine) {
        self.plugin = plugin
        self.engine = engine
    }

    private var activePlugin: FloatyChatheadsPlugin? {
        guard let plugin, let engine, plugin.isActiveOverlay(engine) else { return nil }
        return plugin
    }

    func resizeContent(width: Int64, height: Int64) throws {
        try activePlugin?.resizeContent(width: width, height: height)
    }

    func updateFlag(flagIndex: Int64) throws {
        try activePlugin?.updateFlag(flagIndex: flagIndex)
    }

    func closeOverlay() throws {
        try activePlugin?.closeOverlay()
    }

    func getOverlayPosition() throws -> OverlayPositionMessage {
        return try activePlugin?.getOverlayPosition() ?? OverlayPositionMessage(x: 0, y: 0)
    }

    func updateBadgeFromOverlay(count: Int64) throws {
        try activePlugin?.updateBadgeFromOverlay(count: count)
    }

    func getDebugInfo() throws -> [String?: Any?] {
        return try activePlugin?.getDebugInfo() ?? ["isOverlayActive": false]
    }
}
