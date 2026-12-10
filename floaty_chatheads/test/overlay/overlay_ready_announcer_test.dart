import 'package:floaty_chatheads/src/overlay/overlay_ready_announcer.dart';
import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart'
    show FloatyChannels;
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(
    () => messenger.setMockMessageHandler(FloatyChannels.messenger, null),
  );

  void answer(Object? Function(int call) reply) {
    var calls = 0;
    messenger.setMockMessageHandler(FloatyChannels.messenger, (data) async {
      final message = FloatyChannels.codec.decodeMessage(data);
      expect((message! as Map)[FloatyChannels.envelope], FloatyChannels.ready);
      return FloatyChannels.codec.encodeMessage(reply(calls++));
    });
  }

  test('repeats the announcement until it is acknowledged', () async {
    var sent = 0;
    answer((call) {
      sent = call + 1;
      return call < 3 ? null : FloatyChannels.pong;
    });

    expect(await OverlayReadyAnnouncer.announce(), isTrue);
    expect(sent, 4);
  });

  test('stops after the first acknowledgement', () async {
    var sent = 0;
    answer((call) {
      sent = call + 1;
      return FloatyChannels.pong;
    });

    expect(await OverlayReadyAnnouncer.announce(), isTrue);
    expect(sent, 1);
  });

  test('stop ends an announcement that is not acknowledged', () async {
    var sent = 0;
    answer((call) {
      sent = call + 1;
      return null;
    });

    final announced = OverlayReadyAnnouncer.announce();
    OverlayReadyAnnouncer.stop();
    expect(await announced, isFalse);
    expect(sent, 1);
  });
}
