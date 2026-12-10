import 'dart:typed_data';

import 'package:floaty_chatheads_android/floaty_chatheads_android.dart';
import 'package:floaty_chatheads_android/src/generated/floaty_chatheads_api.g.dart'
    as pigeon;
import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';
import 'package:floaty_chatheads_platform_interface/overlay_api.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/pigeon_host_recorder.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late PigeonHostRecorder recorder;
  late FloatyChatheadsAndroid platform;

  setUp(() {
    recorder = PigeonHostRecorder(
      replies: <String, Object?>{
        'FloatyHostApi.checkPermission': true,
        'FloatyHostApi.requestPermission': false,
        'FloatyHostApi.isChatHeadActive': true,
        'FloatyOverlayHostApi.getOverlayPosition': OverlayPositionMessage(
          x: 12,
          y: 34.5,
        ),
      },
    )..install();
    platform = FloatyChatheadsAndroid();
  });

  tearDown(() => recorder.uninstall());

  group('FloatyChatheadsAndroid host calls', () {
    test('return the values answered by the host', () async {
      expect(await platform.checkPermission(), isTrue);
      expect(await platform.requestPermission(), isFalse);
      expect(await platform.isActive(), isTrue);
      expect(
        await platform.getOverlayPosition(),
        const OverlayPosition(x: 12, y: 34.5),
      );
    });

    test('send no arguments for argument-free commands', () async {
      await platform.closeChatHead();
      await platform.expandChatHead();
      await platform.collapseChatHead();
      await platform.closeOverlay();
      expect(recorder.calls.keys, <String>[
        'FloatyHostApi.closeChatHead',
        'FloatyHostApi.expandChatHead',
        'FloatyHostApi.collapseChatHead',
        'FloatyOverlayHostApi.closeOverlay',
      ]);
      expect(recorder.calls.values, everyElement(isNull));
    });

    test('forward their arguments to the host', () async {
      final bytes = Uint8List.fromList(<int>[1, 2, 3, 4]);
      await platform.removeChatHead('head-1');
      await platform.resizeContent(200, 300);
      await platform.updateFlag(OverlayFlag.clickThrough);
      await platform.updateBadge(7);
      await platform.updateChatHeadIcon('head-2', bytes, 1, 1);
      expect(recorder.calls['FloatyHostApi.removeChatHead'], <Object?>[
        'head-1',
      ]);
      expect(recorder.calls['FloatyOverlayHostApi.resizeContent'], <Object?>[
        200,
        300,
      ]);
      expect(recorder.calls['FloatyOverlayHostApi.updateFlag'], <Object?>[
        OverlayFlag.clickThrough.index,
      ]);
      expect(recorder.calls['FloatyHostApi.updateBadge'], <Object?>[7]);
      expect(recorder.calls['FloatyHostApi.updateChatHeadIcon'], <Object?>[
        'head-2',
        bytes,
        1,
        1,
      ]);
    });

    test('addChatHead sends the mapped Pigeon config', () async {
      await platform.addChatHead(
        const AddChatHeadConfig(id: 'head-3', iconAsset: 'assets/a.png'),
      );
      final args = recorder.calls['FloatyHostApi.addChatHead']!;
      final config = args.single! as pigeon.AddChatHeadConfig;
      expect(config.id, 'head-3');
      expect(config.iconAsset, 'assets/a.png');
      expect(config.iconSource?.path, 'assets/a.png');
    });
  });
}
