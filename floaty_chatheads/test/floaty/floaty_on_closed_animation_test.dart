import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:floaty_chatheads/src/floaty_channel.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/chatheads_harness.dart';
import '../helpers/messenger_delivery.dart';
import '../helpers/mock_floaty_chatheads_platform.dart';
import '../helpers/reset_floaty.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  useSyntheticImageEncoder();

  group('Floaty', () {
    late MockFloatyChatheadsPlatform platform;

    setUp(() {
      resetFloaty();
      FloatyChannel.reset();
      platform = installMockChatheadsPlatform();
    });

    setUpAll(registerChatheadsFallbacks);

    tearDown(resetFloaty);

    group('onClosed', () {
      test('returns a broadcast stream', () {
        Floaty.onClosed
          ..listen((_) {})
          ..listen((_) {});
      });

      test('disposes animation when matching ID is closed', () async {
        when(() => platform.showChatHead(any())).thenAnswer((_) async {});
        when(() => platform.updateChatHeadIcon(any(), any(), any(), any()))
            .thenAnswer((_) async {});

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

        Floaty.onClosed.listen((_) {});

        await deliverMessengerMessage({
          '__floaty__': '_floaty_closed',
          '_floaty_closed': {'id': 'default'},
        });
        expect(Floaty.isIconAnimating, isFalse);
      });

      test(
        'does not dispose animation when non-matching ID is closed',
        () async {
          when(() => platform.showChatHead(any())).thenAnswer((_) async {});
          when(() => platform.updateChatHeadIcon(any(), any(), any(), any()))
              .thenAnswer((_) async {});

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

          Floaty.onClosed.listen((_) {});

          await deliverMessengerMessage({
            '__floaty__': '_floaty_closed',
            '_floaty_closed': {'id': 'other-bubble'},
          });
          expect(Floaty.isIconAnimating, isTrue);
        },
      );
    });
  });
}
