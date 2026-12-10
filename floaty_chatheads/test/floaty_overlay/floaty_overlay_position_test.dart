import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:floaty_chatheads_platform_interface/overlay_api.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('FloatyOverlay.getOverlayPosition decodes the typed reply', () async {
    const channel = BasicMessageChannel<Object?>(
      'dev.flutter.pigeon.floaty_chatheads.'
      'FloatyOverlayHostApi.getOverlayPosition',
      FloatyOverlayHostApi.pigeonChannelCodec,
    );
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          ..setMockDecodedMessageHandler<Object?>(
            channel,
            (_) async => <Object?>[OverlayPositionMessage(x: 8, y: 120.5)],
          );
    addTearDown(
      () => messenger.setMockDecodedMessageHandler<Object?>(channel, null),
    );

    final position = await FloatyOverlay.getOverlayPosition();

    expect(position.x, 8);
    expect(position.y, 120.5);
  });
}
