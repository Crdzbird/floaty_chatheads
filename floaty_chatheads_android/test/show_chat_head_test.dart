import 'package:floaty_chatheads_android/floaty_chatheads_android.dart';
import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/pigeon_host_recorder.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('FloatyChatheadsAndroid.showChatHead', () {
    test('skips the readiness check for a zero timeout', () async {
      final recorder = PigeonHostRecorder(overlayReady: false)..install();
      addTearDown(recorder.uninstall);

      await FloatyChatheadsAndroid().showChatHead(
        const ChatHeadConfig(readyTimeout: Duration.zero),
      );

      expect(recorder.calls.keys, <String>['FloatyHostApi.showChatHead']);
    });

    test(
      'closes the chat head and throws when the overlay never answers',
      () async {
        final recorder = PigeonHostRecorder(overlayReady: false)..install();
        addTearDown(recorder.uninstall);

        await expectLater(
          FloatyChatheadsAndroid().showChatHead(
            const ChatHeadConfig(
              entryPoint: 'customOverlay',
              readyTimeout: Duration(milliseconds: 50),
            ),
          ),
          throwsA(
            isA<FloatyOverlayNotReadyException>()
                .having((e) => e.entryPoint, 'entryPoint', 'customOverlay')
                .having(
                  (e) => e.timeout,
                  'timeout',
                  const Duration(milliseconds: 50),
                ),
          ),
        );
        expect(recorder.calls.keys, <String>[
          'FloatyHostApi.showChatHead',
          'FloatyHostApi.closeChatHead',
        ]);
      },
    );
  });
}
