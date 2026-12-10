import 'package:floaty_chatheads_android/floaty_chatheads_android.dart';
import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';
import 'package:floaty_chatheads_platform_interface/overlay_api.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('getOverlayPosition decodes the typed Pigeon reply', () async {
    const channel = BasicMessageChannel<Object?>(
      'dev.flutter.pigeon.floaty_chatheads.'
      'FloatyOverlayHostApi.getOverlayPosition',
      FloatyOverlayHostApi.pigeonChannelCodec,
    );
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          ..setMockDecodedMessageHandler<Object?>(
            channel,
            (_) async => <Object?>[OverlayPositionMessage(x: 24, y: 96.5)],
          );
    addTearDown(
      () => messenger.setMockDecodedMessageHandler<Object?>(channel, null),
    );

    expect(
      await FloatyChatheadsAndroid().getOverlayPosition(),
      const OverlayPosition(x: 24, y: 96.5),
    );
  });
}
