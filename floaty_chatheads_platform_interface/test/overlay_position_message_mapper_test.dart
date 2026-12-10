import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';
import 'package:floaty_chatheads_platform_interface/overlay_api.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('toOverlayPosition copies both coordinates', () {
    final message = OverlayPositionMessage(x: 12.5, y: -4);
    expect(message.toOverlayPosition(), const OverlayPosition(x: 12.5, y: -4));
  });

  test('OverlayPositionMessage survives the Pigeon codec', () {
    const codec = FloatyOverlayHostApi.pigeonChannelCodec;
    final encoded = codec.encodeMessage(<Object?>[
      OverlayPositionMessage(x: 3, y: 7.25),
    ]);
    final decoded = codec.decodeMessage(encoded)! as List<Object?>;
    final message = decoded.single! as OverlayPositionMessage;
    expect(message.toOverlayPosition(), const OverlayPosition(x: 3, y: 7.25));
  });
}
