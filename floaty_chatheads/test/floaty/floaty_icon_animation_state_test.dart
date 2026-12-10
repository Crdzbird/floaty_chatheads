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
      test('isIconAnimating is false by default', () {
        expect(Floaty.isIconAnimating, isFalse);
      });

      test('stopIconAnimation is safe without animation', () {
        Floaty.stopIconAnimation();
        expect(Floaty.isIconAnimating, isFalse);
      });

      test('startIconAnimation is safe without animation', () {
        Floaty.startIconAnimation();
        expect(Floaty.isIconAnimating, isFalse);
      });

      testWidgets(
        'showChatHead with iconBuilder creates and starts animation',
        (tester) async {
          when(() => platform.showChatHead(any())).thenAnswer((_) async {});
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

          Floaty.stopIconAnimation();
          expect(Floaty.isIconAnimating, isFalse);

          Floaty.startIconAnimation();
          expect(Floaty.isIconAnimating, isTrue);

          resetFloaty();
          expect(Floaty.isIconAnimating, isFalse);
        },
      );

      testWidgets('showWith with iconWidget renders static icon', (
        tester,
      ) async {
        when(() => platform.showChatHead(any())).thenAnswer((_) async {});

        await Floaty.showWith(
          const FloatyOptions(
            icon: FloatyIconOptions(
              widget: SizedBox(width: 10, height: 10),
              size: 10,
              pixelRatio: 1,
            ),
          ),
        );

        expect(Floaty.isIconAnimating, isFalse);
        verify(() => platform.showChatHead(any())).called(1);
      });
    });
  });
}
