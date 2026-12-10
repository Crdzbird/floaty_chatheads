import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:floaty_chatheads/testing.dart';
import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart'
    show FloatyChatheadsPlatform;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/chatheads_harness.dart';
import '../helpers/slow_show_platform.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  useSyntheticImageEncoder();

  tearDown(FloatyChatheads.dispose);

  test('a show requested while one runs shares it', () async {
    final platform = SlowShowPlatform();
    FloatyChatheadsPlatform.instance = platform;

    final first = FloatyChatheads.showChatHead(entryPoint: 'a');
    final second = FloatyChatheads.showChatHead(entryPoint: 'b');
    platform.release.complete();
    await Future.wait([first, second]);

    expect(platform.shows, 1);
    expect(platform.lastConfig?.entryPoint, 'a');

    await FloatyChatheads.showChatHead(entryPoint: 'c');
    expect(platform.shows, 2);
  });

  testWidgets('widget icons warm the engine up while they render', (
    tester,
  ) async {
    final platform = FakeFloatyPlatform();
    FloatyChatheadsPlatform.instance = platform;

    await FloatyChatheads.showChatHead(
      entryPoint: 'iconOverlay',
      iconWidget: const SizedBox(width: 10, height: 10),
      iconSize: 10,
      iconPixelRatio: 1,
    );

    expect(platform.prewarmedEntryPoints, ['iconOverlay']);
  });

  test('a show without widget icons does not prewarm', () async {
    final platform = FakeFloatyPlatform();
    FloatyChatheadsPlatform.instance = platform;

    await FloatyChatheads.showChatHead(
      keepEngineWarm: const Duration(seconds: 30),
    );

    expect(platform.prewarmedEntryPoints, isEmpty);
    expect(platform.lastConfig?.keepEngineWarm, const Duration(seconds: 30));
  });

  test('Floaty.prewarm forwards the entry point', () async {
    final platform = FakeFloatyPlatform();
    FloatyChatheadsPlatform.instance = platform;

    await Floaty.prewarm(entryPoint: 'early');

    expect(platform.prewarmedEntryPoints, ['early']);
  });
}
