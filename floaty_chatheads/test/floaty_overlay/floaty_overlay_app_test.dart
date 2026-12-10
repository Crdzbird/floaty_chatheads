import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:floaty_chatheads/src/floaty_channel.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/messenger_delivery.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  void reset() {
    FloatyConnectionState.dispose();
    FloatyOverlay.dispose();
    FloatyChannel.reset();
  }

  group('FloatyOverlayApp', () {
    setUp(reset);

    tearDown(reset);

    testWidgets('run shows the child with banner and observers', (
      tester,
    ) async {
      final observer = NavigatorObserver();
      FloatyOverlayApp.run(
        const Text('overlay'),
        debugBanner: true,
        navigatorObservers: [observer],
      );
      await tester.pump();

      expect(find.text('overlay'), findsOneWidget);
      expect(find.byType(CheckedModeBanner), findsOneWidget);
      expect(observer.navigator, isNotNull);
    });

    testWidgets('run sets up the overlay message handlers', (tester) async {
      FloatyOverlayApp.run(const SizedBox());
      await tester.pump();

      final received = await tester.runAsync(() async {
        final received = <Object?>[];
        final sub = FloatyOverlay.onData.listen(received.add);
        await deliverMessengerMessage('hello');
        await sub.cancel();
        return received;
      });
      expect(received, ['hello']);
    });

    testWidgets('runScoped wraps the child in a FloatyScope', (tester) async {
      FloatyOverlayApp.runScoped(
        Builder(
          builder: (context) => Text(
            FloatyScope.maybeOf(context) == null ? 'unscoped' : 'scoped',
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(FloatyScope), findsOneWidget);
      expect(find.text('scoped'), findsOneWidget);
      expect(find.byType(CheckedModeBanner), findsNothing);
    });
  });
}
