import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart'
    show FloatyChannels;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FloatyConnectionState.dispose();
    FloatyOverlay.dispose();
    FloatyOverlay.setUp();
    FloatyConnectionState.setUp();
  });

  tearDown(FloatyOverlay.dispose);

  testWidgets('FloatyScope keeps only the last 200 messages', (tester) async {
    FloatyScopeData? data;
    await tester.pumpWidget(
      FloatyScope(
        child: Builder(
          builder: (context) {
            data = FloatyScope.of(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    for (var i = 0; i < 205; i++) {
      await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .handlePlatformMessage(
            FloatyChannels.messenger,
            FloatyChannels.codec.encodeMessage(i),
            (_) {},
          );
    }
    await tester.pump();

    expect(data!.messages, hasLength(200));
    expect(data!.messages.first, 5);
    expect(data!.lastMessage, 204);
  });
}
