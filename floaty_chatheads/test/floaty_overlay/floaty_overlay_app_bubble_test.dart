import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:floaty_chatheads/src/floaty_channel.dart';
import 'package:floaty_chatheads/src/overlay_app/compact_switch.dart';
import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart'
    show FloatyChannels;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  void reset() {
    FloatyConnectionState.dispose();
    FloatyOverlay.dispose();
    FloatyChannel.reset();
  }

  setUp(() {
    reset();
    messenger.setMockMessageHandler(
      FloatyChannels.messenger,
      (_) async => FloatyChannels.codec.encodeMessage(FloatyChannels.pong),
    );
  });

  tearDown(() {
    messenger.setMockMessageHandler(FloatyChannels.messenger, null);
    reset();
  });

  testWidgets('run with a bubble switches on the overlay size', (tester) async {
    addTearDown(tester.view.reset);
    FloatyOverlayApp.run(const Text('panel'), bubble: const Text('bubble'));
    await tester.pump();

    expect(find.byType(CompactSwitch), findsOneWidget);
    expect(find.text('panel'), findsOneWidget);
    expect(find.text('bubble'), findsNothing);

    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size.square(FloatyBubble.compactSize - 1);
    await tester.pump();

    expect(find.text('bubble'), findsOneWidget);
  });
}
