import 'package:floaty_chatheads/src/animated_widget_icon.dart';
import 'package:floaty_chatheads/testing.dart';
import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/animated_icon_test_setup.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  animatedIconTestSetup();

  testWidgets('loop renders one cycle once and stops natively', (tester) async {
    final platform = FakeFloatyPlatform();
    FloatyChatheadsPlatform.instance = platform;
    final icon = AnimatedWidgetIcon(
      id: 'bubble',
      builder: (t) => SizedBox(width: 10 * t + 1, height: 10),
      fps: 4,
      size: 10,
      pixelRatio: 1,
      duration: const Duration(milliseconds: 500),
      loop: true,
    )..start();

    expect(icon.isRunning, isTrue);
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );

    expect(platform.lastIconLoopFrames, hasLength(2));
    expect(platform.lastIconBytes, isNull);

    icon.stop();
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    expect(icon.isRunning, isFalse);
    expect(platform.lastIconLoopFrames, isEmpty);
  });
}
