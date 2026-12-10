import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:floaty_chatheads/src/floaty_channel.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/chatheads_harness.dart';
import '../helpers/messenger_delivery.dart';
import '../helpers/reset_floaty.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  useSyntheticImageEncoder();

  group('Floaty', () {
    setUp(() {
      resetFloaty();
      FloatyChannel.reset();
      installMockChatheadsPlatform();
    });

    setUpAll(registerChatheadsFallbacks);

    tearDown(resetFloaty);

    group('onClosed', () {
      test('emits chathead ID from system envelope', () async {
        final ids = <String>[];
        Floaty.onClosed.listen(ids.add);

        await deliverMessengerMessage({
          '__floaty__': '_floaty_closed',
          '_floaty_closed': {'id': 'bubble1'},
        });
        expect(ids, ['bubble1']);
      });

      test('defaults to "default" when id is absent', () async {
        final ids = <String>[];
        Floaty.onClosed.listen(ids.add);

        await deliverMessengerMessage({
          '__floaty__': '_floaty_closed',
          '_floaty_closed': <String, dynamic>{},
        });
        expect(ids, ['default']);
      });

      test('dispose unregisters handler and stops emitting', () async {
        final ids = <String>[];
        Floaty.onClosed.listen(ids.add);

        resetFloaty();

        await deliverMessengerMessage({
          '__floaty__': '_floaty_closed',
          '_floaty_closed': {'id': 'bubble2'},
        });
        expect(ids, isEmpty);
      });

      test('re-attaches handler after dispose + re-access', () async {
        Floaty.onClosed;
        resetFloaty();

        final ids = <String>[];
        Floaty.onClosed.listen(ids.add);

        await deliverMessengerMessage({
          '__floaty__': '_floaty_closed',
          '_floaty_closed': {'id': 'bubble3'},
        });
        expect(ids, ['bubble3']);
      });
    });
  });
}
