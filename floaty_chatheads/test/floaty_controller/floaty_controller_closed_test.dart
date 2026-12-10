import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:floaty_chatheads/src/floaty_channel.dart';
import 'package:floaty_chatheads/testing.dart';
import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/channel_test_messages.dart';
import '../helpers/reset_floaty.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('FloatyController after a native close', () {
    late FakeFloatyPlatform fake;

    setUp(() {
      fake = FakeFloatyPlatform();
      FloatyChatheadsPlatform.instance = fake;
      resetFloaty();
      FloatyChannel.reset();
    });

    test('isActive turns false and toggle shows again', () async {
      final controller = FloatyController(
        options: const FloatyOptions(entryPoint: 'test'),
      );
      expect(await controller.show(), isTrue);
      expect(controller.isActive, isTrue);

      await channelSimulateMessage(
        channelSystemEnvelope('_floaty_closed', {'id': 'default'}),
      );
      expect(controller.isActive, isFalse);

      fake.reset();
      expect(await controller.toggle(), isTrue);
      expect(fake.showChatHeadCalled, isTrue);
      controller.dispose();
    });

    test('dispose leaves other onClosed listeners attached', () async {
      final closed = <String>[];
      final sub = Floaty.onClosed.listen(closed.add);
      FloatyController(
        options: const FloatyOptions(entryPoint: 'test'),
      ).dispose();

      await channelSimulateMessage(
        channelSystemEnvelope('_floaty_closed', {'id': 'a'}),
      );
      expect(closed, ['a']);
      await sub.cancel();
    });

    test('defaults to the card size like Floaty.show', () async {
      final controller = FloatyController(
        options: const FloatyOptions(entryPoint: 'test'),
      );
      await controller.show();
      expect(fake.lastConfig?.sizePreset, ContentSizePreset.card);
      controller.dispose();
    });
  });
}
