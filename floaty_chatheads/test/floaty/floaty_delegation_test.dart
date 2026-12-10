import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:floaty_chatheads/src/floaty_channel.dart';
import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/messenger_delivery.dart';
import '../helpers/mock_floaty_chatheads_platform.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = BasicMessageChannel<Object?>(
    FloatyChannels.messenger,
    FloatyChannels.codec,
  );

  group('Floaty delegation', () {
    late MockFloatyChatheadsPlatform platform;

    setUp(() {
      FloatyChatheads.dispose();
      FloatyChannel.reset();
      platform = MockFloatyChatheadsPlatform();
      FloatyChatheadsPlatform.instance = platform;
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockDecodedMessageHandler<Object?>(channel, null);
      FloatyChatheads.dispose();
      FloatyChannel.reset();
    });

    test('close, expand and collapse reach the platform', () async {
      when(platform.closeChatHead).thenAnswer((_) async {});
      when(platform.expandChatHead).thenAnswer((_) async {});
      when(platform.collapseChatHead).thenAnswer((_) async {});
      await Floaty.expand();
      await Floaty.collapse();
      await Floaty.close();
      verifyInOrder([
        platform.expandChatHead,
        platform.collapseChatHead,
        platform.closeChatHead,
      ]);
    });

    test('isActive returns the platform answer', () async {
      when(platform.isActive).thenAnswer((_) async => true);
      expect(await Floaty.isActive(), isTrue);
      when(platform.isActive).thenAnswer((_) async => false);
      expect(await Floaty.isActive(), isFalse);
    });

    test('updateBadge forwards the count', () async {
      when(() => platform.updateBadge(any())).thenAnswer((_) async {});
      await Floaty.updateBadge(5);
      verify(() => platform.updateBadge(5)).called(1);
    });

    test('send writes the data to the messenger channel', () async {
      final sent = <Object?>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockDecodedMessageHandler<Object?>(channel, (message) async {
            sent.add(message);
            return null;
          });
      await Floaty.send({'count': 2});
      expect(sent, [
        {'count': 2},
      ]);
    });

    test('onData emits raw overlay messages', () async {
      final received = <Object?>[];
      final sub = Floaty.onData.listen(received.add);
      await deliverMessengerMessage('from-overlay');
      expect(received, ['from-overlay']);
      await sub.cancel();
    });
  });
}
