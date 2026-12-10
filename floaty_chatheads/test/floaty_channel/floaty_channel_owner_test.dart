import 'package:floaty_chatheads/src/floaty_channel.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/channel_test_messages.dart';
import '../helpers/reset_floaty.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    resetFloaty();
    FloatyChannel.reset();
  });

  Future<void> deliverState() => channelSimulateMessage(
    channelSystemEnvelope('_floaty_state', {
      'full': true,
      'data': <String, dynamic>{},
    }),
  );

  test('a second handler on the same prefix throws a StateError', () {
    void firstHandler(Map<String, dynamic> data) {}
    void secondHandler(Map<String, dynamic> data) {}

    FloatyChannel.registerHandler('_floaty_state', firstHandler);
    expect(
      () => FloatyChannel.registerHandler('_floaty_state', secondHandler),
      throwsA(isA<StateError>()),
    );
  });

  test('registering the same handler twice is allowed', () {
    void handler(Map<String, dynamic> data) {}

    FloatyChannel.registerHandler('_floaty_state', handler);
    expect(
      () => FloatyChannel.registerHandler('_floaty_state', handler),
      returnsNormally,
    );
  });

  test('unregistering a stale handler keeps the current owner', () async {
    final received = <Map<String, dynamic>>[];
    void stale(Map<String, dynamic> data) {}

    FloatyChannel.registerHandler('_floaty_state', received.add);
    FloatyChannel.unregisterHandler('_floaty_state', stale);
    FloatyChannel.ensureListening();

    await deliverState();
    expect(received, hasLength(1));
  });

  test('unregistering without a handler removes any owner', () async {
    final received = <Map<String, dynamic>>[];
    FloatyChannel.registerHandler('_floaty_state', received.add);
    FloatyChannel.unregisterHandler('_floaty_state');
    FloatyChannel.ensureListening();

    await deliverState();
    expect(received, isEmpty);
  });
}
