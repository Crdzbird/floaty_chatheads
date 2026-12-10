import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/chatheads_harness.dart';
import '../helpers/mock_floaty_chatheads_platform.dart';
import '../helpers/reset_floaty.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  useSyntheticImageEncoder();

  group('Floaty', () {
    late MockFloatyChatheadsPlatform platform;

    setUp(() => platform = installMockChatheadsPlatform());

    setUpAll(registerChatheadsFallbacks);

    tearDown(resetFloaty);

    test('showWith skips icon rendering without native icons', () async {
      when(() => platform.supportsNativeIcons).thenReturn(false);
      when(() => platform.showChatHead(any())).thenAnswer((_) async {});
      await Floaty.showWith(
        FloatyOptions(
          icon: FloatyIconOptions(
            builder: (_) => const SizedBox(width: 4, height: 4),
            animate: true,
          ),
        ),
      );
      final captured = verify(
        () => platform.showChatHead(captureAny()),
      ).captured;
      expect((captured.first as ChatHeadConfig).assets, isNull);
      expect(Floaty.isIconAnimating, isFalse);
    });

    test('addChatHead skips widget rendering without native icons', () async {
      when(() => platform.supportsNativeIcons).thenReturn(false);
      when(() => platform.addChatHead(any())).thenAnswer((_) async {});
      await Floaty.addChatHead(
        id: 'b',
        iconWidget: const SizedBox(width: 4, height: 4),
      );
      final captured = verify(
        () => platform.addChatHead(captureAny()),
      ).captured;
      expect((captured.first as AddChatHeadConfig).iconSource, isNull);
    });

    test('showWith passes readyTimeout through', () async {
      when(() => platform.showChatHead(any())).thenAnswer((_) async {});
      await Floaty.showWith(const FloatyOptions(readyTimeout: Duration.zero));
      final captured = verify(
        () => platform.showChatHead(captureAny()),
      ).captured;
      expect((captured.first as ChatHeadConfig).readyTimeout, Duration.zero);
    });

    test('showWith passes panelAnchor through', () async {
      when(() => platform.showChatHead(any())).thenAnswer((_) async {});
      await Floaty.showWith(const FloatyOptions(panelAnchor: PanelAnchor.auto));
      final captured = verify(
        () => platform.showChatHead(captureAny()),
      ).captured;
      final config = captured.first as ChatHeadConfig;
      expect(config.panelAnchor, equals(PanelAnchor.auto));
    });
  });
}
