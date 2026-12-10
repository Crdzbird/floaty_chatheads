@preconcurrency import Flutter
import Foundation

/// Relays the shared messenger channel between the main app engine and the
/// overlay engine as raw bytes. User payloads are never decoded natively,
/// both Dart sides use the standard codec. Every relayed message is
/// answered exactly once, with `nil` when the receiving side is gone.
@MainActor
final class MessengerBridge {

    /// Name of the shared channel on both engines.
    nonisolated static let channel = "ni.devotion.floaty_head/messenger"

    /// Reply the overlay isolate sends to a ping once it is listening.
    nonisolated static let pong = "_floaty_pong"

    private static let envelope = "__floaty__"
    private static let themePrefix = "_floaty_theme"
    private static let closedKey = "_floaty_closed"

    private var mainMessenger: FlutterBinaryMessenger?
    private var overlayMessenger: FlutterBinaryMessenger?

    /// Encoded palette message re-sent once the overlay proves it is
    /// listening, either by sending a message or by answering a ping.
    private var pendingPalette: Data?

    /// Replies of main app messages forwarded to the overlay that have not
    /// been answered yet, keyed by a forward token.
    private var pendingReplies: [Int: FlutterBinaryReply] = [:]
    private var nextToken = 0

    /// Whether an overlay messenger is attached.
    var hasOverlay: Bool { overlayMessenger != nil }

    /// Whether the theme palette still waits for the overlay to listen.
    var isPaletteUnconfirmed: Bool { pendingPalette != nil }

    /// Number of forwarded messages still waiting for the overlay.
    var pendingReplyCount: Int { pendingReplies.count }

    /// Encodes a natively created message with the standard codec.
    static func encode(_ message: Any) -> Data? {
        FlutterStandardMessageCodec.sharedInstance().encode(message)
    }

    /// Builds the `_floaty_theme` system message for [palette], dropping
    /// unset colors.
    static func paletteMessage(_ palette: [String?: Int64?]) -> [String: Any] {
        var colors: [String: Int64] = [:]
        for (key, value) in palette {
            guard let key, let value else { continue }
            colors[key] = value
        }
        return [envelope: themePrefix, themePrefix: colors]
    }

    /// Listens on the main app engine and forwards its messages to the
    /// overlay.
    func attachMain(_ messenger: FlutterBinaryMessenger) {
        mainMessenger = messenger
        messenger.setMessageHandlerOnChannel(Self.channel) { [weak self] message, reply in
            MainActor.assumeIsolated {
                guard let self else {
                    reply(nil)
                    return
                }
                self.forwardToOverlay(message, reply: reply)
            }
        }
    }

    /// Listens on the overlay engine, forwards its messages to the main
    /// app and sends [palette] when one is given. Another overlay attached
    /// before is detached first; re-attaching the same engine keeps its
    /// in-flight replies, since that overlay is still there to answer.
    func attachOverlay(_ messenger: FlutterBinaryMessenger, palette: [String?: Int64?]?) {
        if overlayMessenger !== messenger {
            detachOverlay()
            overlayMessenger = messenger
            messenger.setMessageHandlerOnChannel(Self.channel) { [weak self] message, reply in
                MainActor.assumeIsolated {
                    guard let self else {
                        reply(nil)
                        return
                    }
                    self.forwardToMain(message, reply: reply)
                }
            }
        }
        pendingPalette = nil
        guard let palette, let data = Self.encode(Self.paletteMessage(palette)) else { return }
        pendingPalette = data
        messenger.send(onChannel: Self.channel, message: data)
    }

    /// Stops listening on the overlay engine and answers every message
    /// still waiting for it with `nil`.
    func detachOverlay() {
        overlayMessenger?.setMessageHandlerOnChannel(Self.channel, binaryMessageHandler: nil)
        overlayMessenger = nil
        pendingPalette = nil
        failPendingReplies()
    }

    /// Sends a natively created system message to the main app.
    func sendToMain(_ message: [String: Any]) {
        guard let main = mainMessenger, let data = Self.encode(message) else { return }
        main.send(onChannel: Self.channel, message: data)
    }

    /// Tells the main app that the overlay with [id] closed.
    func sendClosed(id: String) {
        sendToMain([Self.envelope: Self.closedKey, Self.closedKey: ["id": id]])
    }

    private func forwardToOverlay(_ message: Data?, reply: @escaping FlutterBinaryReply) {
        guard let overlay = overlayMessenger else {
            reply(nil)
            return
        }
        let token = nextToken
        nextToken += 1
        pendingReplies[token] = reply
        overlay.send(onChannel: Self.channel, message: message) { [weak self] response in
            MainActor.assumeIsolated {
                self?.completeReply(token: token, response: response)
            }
        }
    }

    private func forwardToMain(_ message: Data?, reply: @escaping FlutterBinaryReply) {
        resendPalette()
        guard let main = mainMessenger else {
            reply(nil)
            return
        }
        main.send(onChannel: Self.channel, message: message, binaryReply: reply)
    }

    private func completeReply(token: Int, response: Data?) {
        guard let reply = pendingReplies.removeValue(forKey: token) else { return }
        if pendingPalette != nil, Self.isPong(response) {
            resendPalette()
        }
        reply(response)
    }

    private static func isPong(_ response: Data?) -> Bool {
        guard let response, !response.isEmpty else { return false }
        return FlutterStandardMessageCodec.sharedInstance().decode(response) as? String == pong
    }

    private func failPendingReplies() {
        let replies = Array(pendingReplies.values)
        pendingReplies.removeAll()
        replies.forEach { $0(nil) }
    }

    private func resendPalette() {
        guard let palette = pendingPalette else { return }
        pendingPalette = nil
        overlayMessenger?.send(onChannel: Self.channel, message: palette)
    }
}
