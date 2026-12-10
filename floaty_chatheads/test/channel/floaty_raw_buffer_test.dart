import 'package:floaty_chatheads/src/channel/floaty_raw_buffer.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  group('FloatyRawBuffer', () {
    test('replays messages emitted before the first listener', () async {
      final buffer = FloatyRawBuffer()
        ..emit('a')
        ..emit(2);
      final received = <Object?>[];
      final subscription = buffer.stream.listen(received.add);
      await _settle();
      expect(received, <Object?>['a', 2]);

      buffer.emit('live');
      await _settle();
      expect(received, <Object?>['a', 2, 'live']);
      await subscription.cancel();
    });

    test('keeps at most maxPending messages before a listener', () async {
      final buffer = FloatyRawBuffer();
      for (var i = 0; i < FloatyRawBuffer.maxPending + 5; i++) {
        buffer.emit(i);
      }
      final received = <Object?>[];
      final subscription = buffer.stream.listen(received.add);
      await _settle();
      expect(received, hasLength(FloatyRawBuffer.maxPending));
      expect(received.first, 0);
      expect(received.last, FloatyRawBuffer.maxPending - 1);
      await subscription.cancel();
    });

    test('broadcasts after the first listener has left', () async {
      final buffer = FloatyRawBuffer();
      final first = buffer.stream.listen((_) {});
      await first.cancel();

      buffer.emit('dropped');
      final received = <Object?>[];
      final second = buffer.stream.listen(received.add);
      buffer.emit('kept');
      await _settle();
      expect(received, <Object?>['kept']);
      await second.cancel();
    });

    test('reset drops pending messages and detaches listeners', () async {
      final buffer = FloatyRawBuffer();
      final old = <Object?>[];
      final oldSubscription = buffer.stream.listen(old.add);

      buffer
        ..reset()
        ..emit('after reset');
      await _settle();
      expect(old, isEmpty);

      final received = <Object?>[];
      final subscription = buffer.stream.listen(received.add);
      await _settle();
      expect(received, <Object?>['after reset']);
      await subscription.cancel();
      await oldSubscription.cancel();
    });
  });
}
