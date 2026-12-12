import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart'
    show FloatyChannels;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('FloatyOverlay', () {
    setUp(FloatyOverlay.dispose);

    tearDown(FloatyOverlay.dispose);

    test('setUp processes data messages via BasicMessageChannel', () async {
      FloatyOverlay.setUp();

      final next = FloatyOverlay.onData.first;

      final handler =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      final encoded = FloatyChannels.codec.encodeMessage('hello');
      await handler.handlePlatformMessage(
        'ni.devotion.floaty_head/messenger',
        encoded,
        (data) {},
      );

      await Future<void>.delayed(Duration.zero);

      expect(await next, equals('hello'));
    });

    test('setUp intercepts theme palette messages', () async {
      FloatyOverlay.setUp();

      final palettes = <OverlayColorPalette>[];
      final sub = FloatyOverlay.onPaletteChanged.listen(palettes.add);

      final paletteMessage = {
        '__floaty__': '_floaty_theme',
        '_floaty_theme': {'primary': 0xFF6200EE, 'surface': 0xFFFFFFFF},
      };

      final encoded = FloatyChannels.codec.encodeMessage(paletteMessage);
      await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .handlePlatformMessage(
            'ni.devotion.floaty_head/messenger',
            encoded,
            (data) {},
          );

      await Future<void>.delayed(Duration.zero);

      expect(palettes, isNotEmpty);
      final palette = palettes.last;
      expect(FloatyOverlay.palette, isNotNull);
      expect(palette.primary, isNotNull);
      expect(palette.surface, isNotNull);
      await sub.cancel();
    });

    test('shareData sends the data on the messenger channel', () async {
      const channel = BasicMessageChannel<Object?>(
        FloatyChannels.messenger,
        FloatyChannels.codec,
      );
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      addTearDown(
        () => messenger.setMockDecodedMessageHandler<Object?>(channel, null),
      );
      final sent = <Object?>[];
      messenger.setMockDecodedMessageHandler<Object?>(channel, (message) async {
        sent.add(message);
        return null;
      });
      await FloatyOverlay.shareData({'count': 3});
      expect(sent, [
        {'count': 3},
      ]);
    });
  });
}
