import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';
import 'package:floaty_chatheads_platform_interface/src/method_channel_floaty_chatheads.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'mock_native_host.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('$MethodChannelFloatyChatheads controls', () {
    late MethodChannelFloatyChatheads platform;
    final log = <MethodCall>[];

    setUp(() {
      platform = MethodChannelFloatyChatheads();
      mockNativeHost(platform, log);
    });

    tearDown(() {
      log.clear();
      resetNativeHost(platform);
    });

    test('resizeContent sends width and height', () async {
      await platform.resizeContent(320, 480);
      expect(log, <Matcher>[
        isMethodCall(
          'resizeContent',
          arguments: <String, Object?>{'width': 320, 'height': 480},
        ),
      ]);
    });

    test('updateFlag sends the flag index', () async {
      await platform.updateFlag(OverlayFlag.focusPointer);
      expect(log, <Matcher>[
        isMethodCall(
          'updateFlag',
          arguments: <String, Object?>{'flag': OverlayFlag.focusPointer.index},
        ),
      ]);
    });

    test('updateBadge sends the count', () async {
      await platform.updateBadge(7);
      expect(log, <Matcher>[
        isMethodCall('updateBadge', arguments: <String, Object?>{'count': 7}),
      ]);
    });

    test('expandChatHead and collapseChatHead carry no arguments', () async {
      await platform.expandChatHead();
      await platform.collapseChatHead();
      expect(log, <Matcher>[
        isMethodCall('expandChatHead', arguments: null),
        isMethodCall('collapseChatHead', arguments: null),
      ]);
    });

    test('updateChatHeadIcon sends the pixels and their size', () async {
      final pixels = Uint8List.fromList([1, 2, 3, 4]);
      await platform.updateChatHeadIcon('main', pixels, 1, 1);
      expect(log, <Matcher>[
        isMethodCall(
          'updateChatHeadIcon',
          arguments: <String, Object?>{
            'id': 'main',
            'rgbaBytes': pixels,
            'width': 1,
            'height': 1,
          },
        ),
      ]);
    });

    test('removeChatHead sends the id', () async {
      await platform.removeChatHead('second');
      expect(log, <Matcher>[
        isMethodCall(
          'removeChatHead',
          arguments: <String, Object?>{'id': 'second'},
        ),
      ]);
    });
  });
}
