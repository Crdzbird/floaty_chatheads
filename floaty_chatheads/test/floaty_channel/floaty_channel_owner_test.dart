import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:floaty_chatheads/src/floaty_channel.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/channel_test_messages.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FloatyChatheads.dispose();
    FloatyChannel.reset();
  });

  test('disposing an old owner keeps the newer handler', () async {
    final first = <Map<String, dynamic>>[];
    final second = <Map<String, dynamic>>[];
    void firstHandler(Map<String, dynamic> data) => first.add(data);
    void secondHandler(Map<String, dynamic> data) => second.add(data);

    FloatyChannel.registerHandler('_floaty_state', firstHandler);
    FloatyChannel.registerHandler('_floaty_state', secondHandler);
    FloatyChannel.unregisterHandler('_floaty_state', firstHandler);
    FloatyChannel.ensureListening();

    await channelSimulateMessage(
      channelSystemEnvelope('_floaty_state', {
        'full': true,
        'data': <String, dynamic>{},
      }),
    );
    expect(first, isEmpty);
    expect(second, hasLength(1));
  });

  test('unregistering without a handler removes any owner', () async {
    final received = <Map<String, dynamic>>[];
    FloatyChannel.registerHandler('_floaty_state', received.add);
    FloatyChannel.unregisterHandler('_floaty_state');
    FloatyChannel.ensureListening();

    await channelSimulateMessage(
      channelSystemEnvelope('_floaty_state', {
        'full': true,
        'data': <String, dynamic>{},
      }),
    );
    expect(received, isEmpty);
  });
}
