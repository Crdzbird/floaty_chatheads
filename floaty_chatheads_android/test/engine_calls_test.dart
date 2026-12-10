import 'dart:typed_data';

import 'package:floaty_chatheads_android/floaty_chatheads_android.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/pigeon_host_recorder.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late PigeonHostRecorder recorder;

  setUp(() => recorder = PigeonHostRecorder()..install());

  tearDown(() => recorder.uninstall());

  group('FloatyChatheadsAndroid engine calls', () {
    test('prewarm starts the engine for the entry point', () async {
      await FloatyChatheadsAndroid().prewarm(
        'overlayMain',
        entryPointLibrary: 'package:app/overlay.dart',
      );
      expect(recorder.calls['FloatyHostApi.prewarmEngine'], <Object?>[
        'overlayMain',
        'package:app/overlay.dart',
      ]);
    });

    test('setChatHeadIconLoop sends frames and interval in ms', () async {
      final frames = <Uint8List>[
        Uint8List.fromList(<int>[1, 2, 3, 4]),
        Uint8List.fromList(<int>[5, 6, 7, 8]),
      ];
      await FloatyChatheadsAndroid().setChatHeadIconLoop(
        'head-1',
        frames,
        1,
        1,
        const Duration(milliseconds: 42),
      );
      expect(recorder.calls['FloatyHostApi.setChatHeadIconLoop'], <Object?>[
        'head-1',
        frames,
        1,
        1,
        42,
      ]);
    });
  });
}
