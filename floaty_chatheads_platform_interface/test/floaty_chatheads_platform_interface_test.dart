import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';
import 'package:floaty_chatheads_platform_interface/src/method_channel_floaty_chatheads.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/floaty_chatheads_mock.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('FloatyChatheadsPlatformInterface', () {
    late FloatyChatheadsPlatform original;
    late FloatyChatheadsPlatform platform;

    setUp(() {
      original = FloatyChatheadsPlatform.instance;
      platform = FloatyChatheadsMock();
    });

    tearDown(() => FloatyChatheadsPlatform.instance = original);

    test('defaults to the method channel implementation', () {
      expect(original, isA<MethodChannelFloatyChatheads>());
    });

    test('instance can be replaced by a registered platform', () {
      FloatyChatheadsPlatform.instance = platform;
      expect(FloatyChatheadsPlatform.instance, same(platform));
    });

    test('checkPermission returns true', () async {
      expect(await platform.checkPermission(), isTrue);
    });

    test('requestPermission returns true', () async {
      expect(await platform.requestPermission(), isTrue);
    });

    test('isActive returns false', () async {
      expect(await platform.isActive(), isFalse);
    });

    test('getOverlayPosition returns correct coordinates', () async {
      final pos = await platform.getOverlayPosition();
      expect(pos.x, equals(10));
      expect(pos.y, equals(20));
    });
  });
}
