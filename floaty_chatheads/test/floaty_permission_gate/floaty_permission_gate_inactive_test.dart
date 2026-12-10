import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:floaty_chatheads/testing.dart';
import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeFloatyPlatform fake;

  setUp(() {
    fake = FakeFloatyPlatform();
    FloatyChatheadsPlatform.instance = fake;
  });

  group('FloatyPermissionGate', () {
    testWidgets('skips polling while the app is not resumed', (tester) async {
      fake.permissionGranted = false;

      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: FloatyPermissionGate(
            checkInterval: Duration(milliseconds: 50),
            fallback: Text('Denied'),
            child: Text('Granted'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Denied'), findsOneWidget);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      fake
        ..permissionGranted = true
        ..checkPermissionCalled = false;
      await tester.pump(const Duration(milliseconds: 100));

      expect(fake.checkPermissionCalled, isFalse);
      expect(find.text('Denied'), findsOneWidget);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      expect(fake.checkPermissionCalled, isTrue);
      expect(find.text('Granted'), findsOneWidget);
    });
  });
}
