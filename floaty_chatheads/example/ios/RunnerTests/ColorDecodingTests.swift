import Flutter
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

final class FakeMessenger: NSObject, FlutterBinaryMessenger {
    var handlers: [String: FlutterBinaryMessageHandler] = [:]
    var sent: [(message: Data?, reply: FlutterBinaryReply?)] = []

    func send(onChannel channel: String, message: Data?) {
        sent.append((message, nil))
    }

    func send(onChannel channel: String, message: Data?, binaryReply callback: FlutterBinaryReply?) {
        sent.append((message, callback))
    }

    func setMessageHandlerOnChannel(
        _ channel: String,
        binaryMessageHandler handler: FlutterBinaryMessageHandler?
    ) -> FlutterBinaryMessengerConnection {
        handlers[channel] = handler
        return 1
    }

    func cleanUpConnection(_ connection: FlutterBinaryMessengerConnection) {}

    func deliver(_ message: Data?, onReply: @escaping (Data?) -> Void) {
        handlers[MessengerBridge.channel]?(message, onReply)
    }
}

@MainActor
final class MessengerBridgeTests: XCTestCase {
    private let codec = FlutterStandardMessageCodec.sharedInstance()

    private func makeRelay() -> (MessengerBridge, FakeMessenger, FakeMessenger) {
        let relay = MessengerBridge()
        let main = FakeMessenger()
        let overlay = FakeMessenger()
        relay.attachMain(main)
        relay.attachOverlay(overlay, palette: nil)
        return (relay, main, overlay)
    }

    func testRelaysRawBytesToTheOverlayAndTheReplyBack() {
        let (relay, main, overlay) = makeRelay()
        let payload = Data([0xDE, 0xAD, 0xBE, 0xEF])
        var replies: [Data?] = []
        main.deliver(payload) { replies.append($0) }
        XCTAssertEqual(overlay.sent.count, 1)
        XCTAssertEqual(overlay.sent[0].message, payload)
        overlay.sent[0].reply?(Data([0x01]))
        XCTAssertEqual(replies, [Data([0x01])])
        XCTAssertEqual(relay.pendingReplyCount, 0)
    }

    func testRelaysOverlayBytesToTheMainApp() {
        let (relay, main, overlay) = makeRelay()
        let payload = Data([0x07, 0x01, 0x41])
        var replies: [Data?] = []
        overlay.deliver(payload) { replies.append($0) }
        XCTAssertEqual(main.sent.count, 1)
        XCTAssertEqual(main.sent[0].message, payload)
        main.sent[0].reply?(nil)
        XCTAssertEqual(replies.count, 1)
        XCTAssertTrue(relay.hasOverlay)
    }

    func testAnswersNilWhenNoOverlayIsAttached() {
        let relay = MessengerBridge()
        let main = FakeMessenger()
        relay.attachMain(main)
        var replies: [Data?] = []
        main.deliver(Data([0x00])) { replies.append($0) }
        XCTAssertEqual(replies.count, 1)
        XCTAssertNil(replies[0] as Data?)
    }

    func testDetachAnswersPendingMessagesOnce() {
        let (relay, main, overlay) = makeRelay()
        var replies: [Data?] = []
        main.deliver(Data([0x00])) { replies.append($0) }
        XCTAssertEqual(relay.pendingReplyCount, 1)
        relay.detachOverlay()
        XCTAssertEqual(replies.count, 1)
        XCTAssertNil(replies[0] as Data?)
        overlay.sent[0].reply?(Data([0x01]))
        XCTAssertEqual(replies.count, 1)
        XCTAssertNil(overlay.handlers[MessengerBridge.channel])
    }

    func testReattachingTheSameOverlayKeepsPendingReplies() {
        let (relay, main, overlay) = makeRelay()
        var replies: [Data?] = []
        main.deliver(Data([0x00])) { replies.append($0) }
        relay.attachOverlay(overlay, palette: nil)
        XCTAssertTrue(replies.isEmpty)
        overlay.sent[0].reply?(Data([0x02]))
        XCTAssertEqual(replies, [Data([0x02])])
    }

    func testSendsThePaletteWithTheStandardCodecAndResendsItOnTheFirstPong() throws {
        let relay = MessengerBridge()
        let main = FakeMessenger()
        let overlay = FakeMessenger()
        relay.attachMain(main)
        relay.attachOverlay(overlay, palette: ["primary": 0xFF00_00FF, "unset": nil])
        XCTAssertEqual(overlay.sent.count, 1)
        let decoded = try XCTUnwrap(codec.decode(overlay.sent[0].message) as? [String: Any])
        XCTAssertEqual(decoded["__floaty__"] as? String, "_floaty_theme")
        let colors = try XCTUnwrap(decoded["_floaty_theme"] as? [String: Any])
        XCTAssertEqual((colors["primary"] as? NSNumber)?.int64Value, 0xFF00_00FF)
        XCTAssertNil(colors["unset"])
        XCTAssertTrue(relay.isPaletteUnconfirmed)

        main.deliver(Data([0x00])) { _ in }
        overlay.sent[1].reply?(codec.encode(MessengerBridge.pong))
        XCTAssertEqual(overlay.sent.count, 3)
        XCTAssertEqual(overlay.sent[2].message, overlay.sent[0].message)
        XCTAssertFalse(relay.isPaletteUnconfirmed)

        main.deliver(Data([0x00])) { _ in }
        overlay.sent[3].reply?(codec.encode(MessengerBridge.pong))
        XCTAssertEqual(overlay.sent.count, 4)
    }

    func testResendsThePaletteOnTheFirstOverlayMessage() {
        let relay = MessengerBridge()
        let main = FakeMessenger()
        let overlay = FakeMessenger()
        relay.attachMain(main)
        relay.attachOverlay(overlay, palette: ["primary": 1])
        overlay.deliver(Data([0x00])) { _ in }
        XCTAssertEqual(overlay.sent.count, 2)
        XCTAssertFalse(relay.isPaletteUnconfirmed)
    }

    func testEncodesNativeMessagesForTheMainAppWithTheStandardCodec() throws {
        let relay = MessengerBridge()
        let main = FakeMessenger()
        relay.attachMain(main)
        relay.sendToMain(["__floaty__": "_floaty_closed", "_floaty_closed": ["id": "default"]])
        let decoded = try XCTUnwrap(codec.decode(main.sent[0].message) as? [String: Any])
        XCTAssertEqual(decoded["__floaty__"] as? String, "_floaty_closed")
        XCTAssertEqual((decoded["_floaty_closed"] as? [String: Any])?["id"] as? String, "default")
    }

    func testSendsTheClosedSystemMessageToTheMainApp() throws {
        let relay = MessengerBridge()
        let main = FakeMessenger()
        relay.attachMain(main)
        relay.sendClosed(id: "default")
        let decoded = try XCTUnwrap(codec.decode(main.sent[0].message) as? [String: Any])
        XCTAssertEqual(decoded["__floaty__"] as? String, "_floaty_closed")
        XCTAssertEqual((decoded["_floaty_closed"] as? [String: Any])?["id"] as? String, "default")
    }
}
