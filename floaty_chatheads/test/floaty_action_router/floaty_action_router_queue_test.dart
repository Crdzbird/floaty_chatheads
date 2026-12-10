import 'package:floaty_chatheads/advanced.dart';
import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:floaty_chatheads/src/floaty_channel.dart';
import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart'
    show FloatyChannels;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/messenger_delivery.dart';
import '../helpers/router_ping_action.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const channel = BasicMessageChannel<Object?>(
    FloatyChannels.messenger,
    FloatyChannels.codec,
  );

  setUp(FloatyChannel.reset);

  group('FloatyActionRouter queue behavior', () {
    final sent = <Object?>[];

    setUp(() {
      sent.clear();
      messenger.setMockDecodedMessageHandler<Object?>(channel, (m) async {
        final action = (m! as Map)['_floaty_action'] as Map;
        sent.add((action['payload'] as Map)['value']);
        return null;
      });
      FloatyConnectionState.dispose();
      FloatyConnectionState.setUp();
    });

    tearDown(() {
      messenger.setMockDecodedMessageHandler<Object?>(channel, null);
      FloatyConnectionState.dispose();
    });

    test('dispatch queues actions when overlay is disconnected', () async {
      await deliverMessengerMessage({
        '__floaty__': '_floaty_connection',
        '_floaty_connection': {'connected': false},
      });

      final router = FloatyActionRouter.overlay();
      addTearDown(router.dispose);

      await router.dispatch(RouterPingAction(value: 'queued'));

      expect(router.queueLength, 1);
    });

    test('queueLength reflects queued actions', () async {
      await deliverMessengerMessage({
        '__floaty__': '_floaty_connection',
        '_floaty_connection': {'connected': false},
      });

      final router = FloatyActionRouter.overlay();
      addTearDown(router.dispose);

      await router.dispatch(RouterPingAction(value: 'a'));
      await router.dispatch(RouterPingAction(value: 'b'));
      await router.dispatch(RouterPingAction(value: 'c'));

      expect(router.queueLength, 3);
    });

    test('actions are flushed in order on reconnection', () async {
      await deliverMessengerMessage({
        '__floaty__': '_floaty_connection',
        '_floaty_connection': {'connected': false},
      });

      final router = FloatyActionRouter.overlay();
      addTearDown(router.dispose);

      await router.dispatch(RouterPingAction(value: '1'));
      await router.dispatch(RouterPingAction(value: '2'));
      await router.dispatch(RouterPingAction(value: '3'));

      expect(router.queueLength, 3);

      await deliverMessengerMessage({
        '__floaty__': '_floaty_connection',
        '_floaty_connection': {'connected': true},
      });
      await pumpEventQueue();

      expect(router.queueLength, 0);
      expect(sent, ['1', '2', '3']);
    });
  });
}
