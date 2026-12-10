import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:floaty_chatheads/testing.dart';
import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('each callback fires once across many polls', (tester) async {
    final fake = FakeFloatyPlatform()..permissionGranted = false;
    FloatyChatheadsPlatform.instance = fake;
    var denied = 0;
    var granted = 0;

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: FloatyPermissionGate(
          checkInterval: const Duration(milliseconds: 20),
          onPermissionDenied: () => denied++,
          onPermissionGranted: () => granted++,
          fallback: const Text('Denied'),
          child: const Text('Granted'),
        ),
      ),
    );
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 25));
    }
    expect(denied, 1);

    fake.permissionGranted = true;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 25));
    }
    expect(granted, 1);
    expect(find.text('Granted'), findsOneWidget);
  });
}
