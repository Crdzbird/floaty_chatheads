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

    group('icon animation state', () {
      testWidgets('showWith falls back to assets for close icon', (
        tester,
      ) async {
        when(() => platform.showChatHead(any())).thenAnswer((_) async {});

        const customAssets = ChatHeadAssets(
          icon: IconSource.asset('a_icon.png'),
          closeIcon: IconSource.asset('a_close.png'),
          closeBackground: IconSource.asset('a_bg.png'),
        );

        await Floaty.showWith(
          const FloatyOptions(
            assets: customAssets,
            icon: FloatyIconOptions(
              closeBackgroundWidget: SizedBox(width: 10, height: 10),
              size: 10,
              pixelRatio: 1,
            ),
          ),
        );

        final captured = verify(
          () => platform.showChatHead(captureAny()),
        ).captured;
        final config = captured.first as ChatHeadConfig;
        expect(config.assets!.closeIcon, const IconSource.asset('a_close.png'));
      });

      testWidgets('closeChatHead disposes animation', (tester) async {
        when(() => platform.showChatHead(any())).thenAnswer((_) async {});
        when(() => platform.closeChatHead()).thenAnswer((_) async {});
        when(
          () => platform.updateChatHeadIcon(any(), any(), any(), any()),
        ).thenAnswer((_) async {});

        await Floaty.showWith(
          FloatyOptions(
            icon: FloatyIconOptions(
              builder: (_) => const SizedBox(width: 10, height: 10),
              animate: true,
              size: 10,
              pixelRatio: 1,
            ),
          ),
        );
        expect(Floaty.isIconAnimating, isTrue);

        await Floaty.close();
        expect(Floaty.isIconAnimating, isFalse);

        Floaty.startIconAnimation();
        expect(Floaty.isIconAnimating, isFalse);
      });
    });
  });
}
