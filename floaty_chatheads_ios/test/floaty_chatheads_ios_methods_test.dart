import 'dart:typed_data';

import 'package:floaty_chatheads_ios/floaty_chatheads_ios.dart';
import 'package:floaty_chatheads_ios/src/generated/floaty_chatheads_api.g.dart'
    as pigeon;
import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';
import 'package:floaty_chatheads_platform_interface/overlay_api.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/pigeon_host_mock.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('FloatyChatheadsIOS host calls', () {
    late PigeonHostMock host;
    late FloatyChatheadsIOS platform;

    setUp(() {
      host = PigeonHostMock(<String, Object?>{
        'checkPermission': true,
        'requestPermission': false,
        'isChatHeadActive': true,
        'getOverlayPosition': OverlayPositionMessage(x: 3, y: 4.5),
      })..install();
      platform = FloatyChatheadsIOS();
    });

    tearDown(() => host.uninstall());

    test('returns host replies', () async {
      expect(await platform.checkPermission(), isTrue);
      expect(await platform.requestPermission(), isFalse);
      expect(await platform.isActive(), isTrue);
      expect(
        await platform.getOverlayPosition(),
        const OverlayPosition(x: 3, y: 4.5),
      );
      expect(host.methods, <String>[
        'checkPermission',
        'requestPermission',
        'isChatHeadActive',
        'getOverlayPosition',
      ]);
    });

    test('forwards commands with their arguments', () async {
      await platform.closeChatHead();
      await platform.removeChatHead('b');
      await platform.resizeContent(320, 480);
      await platform.updateFlag(OverlayFlag.clickThrough);
      await platform.closeOverlay();
      await platform.updateBadge(9);
      await platform.expandChatHead();
      await platform.collapseChatHead();
      expect(host.calls.map((c) => '${c.key}${c.value}'), <String>[
        'closeChatHead[]',
        'removeChatHead[b]',
        'resizeContent[320, 480]',
        'updateFlag[${OverlayFlag.clickThrough.index}]',
        'closeOverlay[]',
        'updateBadge[9]',
        'expandChatHead[]',
        'collapseChatHead[]',
      ]);
    });

    test('addChatHead sends the id, icon asset and label', () async {
      await platform.addChatHead(
        const AddChatHeadConfig(id: 'a', iconAsset: 'assets/a.png', label: 'A'),
      );
      expect(
        host.calls.single.value.single,
        pigeon.AddChatHeadConfig(
          id: 'a',
          iconAsset: 'assets/a.png',
          label: 'A',
        ),
      );
    });

    test('does not support native icons', () async {
      expect(platform.supportsNativeIcons, isFalse);
      await platform.updateChatHeadIcon('a', Uint8List(4), 1, 1);
      expect(host.calls, isEmpty);
    });
  });
}
