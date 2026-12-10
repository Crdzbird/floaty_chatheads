import 'dart:typed_data';

import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';
import 'package:floaty_chatheads_platform_interface/src/method_channel_arguments.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('$MethodChannelArguments', () {
    final bytes = Uint8List.fromList([9, 8, 7]);

    test('iconSource serializes every source type', () {
      expect(
        MethodChannelArguments.iconSource(const IconSource.asset('a.png')),
        {'type': 'asset', 'path': 'a.png'},
      );
      expect(
        MethodChannelArguments.iconSource(
          const IconSource.network('https://example.com/a.png'),
        ),
        {'type': 'network', 'path': 'https://example.com/a.png'},
      );
      expect(MethodChannelArguments.iconSource(IconSource.bytes(bytes)), {
        'type': 'bytes',
        'bytes': bytes,
      });
    });

    test('addChatHead includes the icon source only when set', () {
      expect(
        MethodChannelArguments.addChatHead(
          const AddChatHeadConfig(id: 'a', iconAsset: 'a.png'),
        ),
        {'id': 'a', 'iconAsset': 'a.png'},
      );
      expect(
        MethodChannelArguments.addChatHead(
          const AddChatHeadConfig(id: 'b', iconSource: IconSource.asset('b')),
        ),
        {
          'id': 'b',
          'iconAsset': null,
          'iconSource': {'type': 'asset', 'path': 'b'},
        },
      );
    });

    test('chatHeadIcon carries the pixels and their size', () {
      expect(MethodChannelArguments.chatHeadIcon('main', bytes, 3, 1), {
        'id': 'main',
        'rgbaBytes': bytes,
        'width': 3,
        'height': 1,
      });
    });

    test('overlayPosition reads the reply and defaults to zero', () {
      expect(
        MethodChannelArguments.overlayPosition({'x': 4, 'y': 6}),
        const OverlayPosition(x: 4, y: 6),
      );
      expect(
        MethodChannelArguments.overlayPosition({'x': 4}),
        const OverlayPosition(x: 4, y: 0),
      );
      expect(
        MethodChannelArguments.overlayPosition(null),
        const OverlayPosition(x: 0, y: 0),
      );
    });
  });
}
