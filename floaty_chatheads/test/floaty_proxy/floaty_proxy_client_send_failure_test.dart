import 'package:floaty_chatheads/advanced.dart';
import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:floaty_chatheads/src/floaty_channel.dart';
import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart'
    show FloatyChannels;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/reset_floaty.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  TestDefaultBinaryMessenger messenger() =>
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  void reset() {
    messenger().setMockMessageHandler(FloatyChannels.messenger, null);
    FloatyConnectionState.dispose();
    resetFloaty();
    FloatyOverlay.dispose();
    FloatyChannel.reset();
  }

  setUp(reset);

  tearDown(reset);

  group('FloatyProxyClient', () {
    test('call fails with the send error when the channel throws', () async {
      final failure = PlatformException(code: 'send-failed');
      Future<ByteData?> fail(ByteData? message) async => throw failure;
      messenger().setMockMessageHandler(FloatyChannels.messenger, fail);
      final client = FloatyProxyClient(timeout: const Duration(seconds: 30));

      await expectLater(client.call('svc', 'method'), throwsA(same(failure)));

      client.dispose();
    });
  });
}
