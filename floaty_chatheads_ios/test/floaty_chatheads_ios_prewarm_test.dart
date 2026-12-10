import 'package:floaty_chatheads_ios/floaty_chatheads_ios.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/pigeon_host_mock.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('FloatyChatheadsIOS prewarm', () {
    late PigeonHostMock host;

    setUp(() => host = PigeonHostMock()..install());

    tearDown(() => host.uninstall());

    test('starts the engine for the entry point', () async {
      await FloatyChatheadsIOS().prewarm(
        'overlayMain',
        entryPointLibrary: 'package:app/overlay.dart',
      );
      expect(host.methods, <String>['prewarmEngine']);
      expect(host.calls.single.value, <Object?>[
        'overlayMain',
        'package:app/overlay.dart',
      ]);
    });
  });
}
