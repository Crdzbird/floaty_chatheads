import 'dart:typed_data';

import 'package:floaty_chatheads/src/floaty_channel.dart';
import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

Future<Object?> _deliver(Object? message) async {
  ByteData? reply;
  await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .handlePlatformMessage(
        FloatyChannels.messenger,
        FloatyChannels.codec.encodeMessage(message),
        (data) => reply = data,
      );
  return FloatyChannels.codec.decodeMessage(reply);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(FloatyChannel.reset);
  tearDown(FloatyChannel.reset);

  test('raw messages are answered with null, not echoed', () async {
    FloatyChannel.ensureListening();
    final received = <Object?>[];
    FloatyChannel.rawMessages.listen(received.add);

    expect(await _deliver(<String, Object?>{'big': 'payload'}), isNull);
    await Future<void>.delayed(Duration.zero);
    expect(received, [
      {'big': 'payload'},
    ]);
  });

  test('ping is answered with pong', () async {
    FloatyChannel.ensureListening();
    expect(
      await _deliver(<String, Object?>{
        FloatyChannels.envelope: FloatyChannels.ping,
        FloatyChannels.ping: <String, Object?>{},
      }),
      FloatyChannels.pong,
    );
  });

  test('the ready announcement is acknowledged, not emitted', () async {
    FloatyChannel.ensureListening();
    final received = <Object?>[];
    FloatyChannel.rawMessages.listen(received.add);

    expect(
      await _deliver(<String, Object?>{
        FloatyChannels.envelope: FloatyChannels.ready,
        FloatyChannels.ready: <String, Object?>{},
      }),
      FloatyChannels.pong,
    );
    await Future<void>.delayed(Duration.zero);
    expect(received, isEmpty);
  });

  test('received maps keep the Map<String, dynamic> type', () async {
    FloatyChannel.ensureListening();
    final received = <Object?>[];
    FloatyChannel.rawMessages.listen(received.add);

    await _deliver(<String, Object?>{'n': 2.0});
    await Future<void>.delayed(Duration.zero);
    expect(received.single, isA<Map<String, dynamic>>());
    expect((received.single! as Map)['n'], isA<double>());
  });
}
