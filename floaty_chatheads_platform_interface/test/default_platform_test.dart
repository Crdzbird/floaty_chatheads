import 'dart:typed_data';

import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/default_platform.dart';

void main() {
  group('FloatyChatheadsPlatform defaults', () {
    late FloatyChatheadsPlatform platform;

    setUp(() => platform = DefaultPlatform());

    test('draws native icons unless a platform says otherwise', () {
      expect(platform.supportsNativeIcons, isTrue);
    });

    test('lifecycle methods throw UnimplementedError', () {
      expect(platform.checkPermission, throwsUnimplementedError);
      expect(platform.requestPermission, throwsUnimplementedError);
      expect(
        () => platform.showChatHead(const ChatHeadConfig()),
        throwsUnimplementedError,
      );
      expect(platform.closeChatHead, throwsUnimplementedError);
      expect(platform.isActive, throwsUnimplementedError);
      expect(platform.closeOverlay, throwsUnimplementedError);
    });

    test('bubble controls throw UnimplementedError', () {
      expect(
        () => platform.addChatHead(const AddChatHeadConfig(id: 'test')),
        throwsUnimplementedError,
      );
      expect(() => platform.removeChatHead('test'), throwsUnimplementedError);
      expect(() => platform.resizeContent(100, 100), throwsUnimplementedError);
      expect(
        () => platform.updateFlag(OverlayFlag.defaultFlag),
        throwsUnimplementedError,
      );
      expect(platform.getOverlayPosition, throwsUnimplementedError);
      expect(() => platform.updateBadge(3), throwsUnimplementedError);
      expect(platform.expandChatHead, throwsUnimplementedError);
      expect(platform.collapseChatHead, throwsUnimplementedError);
      expect(
        () => platform.updateChatHeadIcon('test', Uint8List(4), 1, 1),
        throwsUnimplementedError,
      );
    });

    test('engine controls throw UnimplementedError', () {
      expect(() => platform.prewarm('overlayMain'), throwsUnimplementedError);
      expect(
        () => platform.setChatHeadIconLoop(
          'test',
          <Uint8List>[Uint8List(4)],
          1,
          1,
          const Duration(milliseconds: 40),
        ),
        throwsUnimplementedError,
      );
    });

    test('the error names the missing method', () {
      expect(
        () => platform.updateBadge(1),
        throwsA(
          isA<UnimplementedError>().having(
            (e) => e.message,
            'message',
            'updateBadge() has not been implemented.',
          ),
        ),
      );
    });
  });
}
