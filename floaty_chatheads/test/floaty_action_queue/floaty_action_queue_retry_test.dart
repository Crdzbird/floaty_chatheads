import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:floaty_chatheads/src/actions/floaty_action_queue.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/messenger_delivery.dart';
import '../helpers/reset_connection_state.dart';
import '../helpers/router_ping_action.dart';

Future<void> _connect({required bool connected}) => deliverMessengerMessage({
  '__floaty__': '_floaty_connection',
  '_floaty_connection': {'connected': connected},
});

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    resetConnectionState();
    FloatyConnectionState.setUp();
  });

  tearDown(resetConnectionState);

  test('a failed send keeps that action and the rest queued', () async {
    final queue = FloatyActionQueue(
      maxSize: 10,
      strategy: QueueOverflowStrategy.dropOldest,
    );
    addTearDown(queue.dispose);
    final sent = <String>[];
    var fail = true;
    queue.flushOnReconnect((action) async {
      final value = (action as RouterPingAction).value;
      if (value == 'b' && fail) throw StateError('offline');
      sent.add(value);
    });

    await _connect(connected: false);
    for (final value in ['a', 'b', 'c']) {
      queue.add(RouterPingAction(value: value));
    }
    await _connect(connected: true);
    expect(sent, ['a']);
    expect(queue.length, 2);

    fail = false;
    await _connect(connected: false);
    await _connect(connected: true);
    expect(sent, ['a', 'b', 'c']);
    expect(queue.length, 0);
  });
}
