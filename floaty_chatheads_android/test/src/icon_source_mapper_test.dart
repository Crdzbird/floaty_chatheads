import 'dart:typed_data';

import 'package:floaty_chatheads_android/src/generated/floaty_chatheads_api.g.dart'
    as pigeon;
import 'package:floaty_chatheads_android/src/icon_source_mapper.dart';
import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('IconSourceMapper', () {
    test('maps an asset source to its path', () {
      final message = const IconSource.asset(
        'assets/a.png',
      ).toPigeonIconSource();

      expect(message.type, pigeon.IconSourceTypeMessage.asset);
      expect(message.path, 'assets/a.png');
      expect(message.bytes, isNull);
    });

    test('maps a network source to its url', () {
      final message = const IconSource.network(
        'https://example.com/b.png',
      ).toPigeonIconSource();

      expect(message.type, pigeon.IconSourceTypeMessage.network);
      expect(message.path, 'https://example.com/b.png');
      expect(message.bytes, isNull);
    });

    test('maps a bytes source to its data', () {
      final data = Uint8List.fromList(<int>[9, 8, 7]);
      final message = IconSource.bytes(data).toPigeonIconSource();

      expect(message.type, pigeon.IconSourceTypeMessage.bytes);
      expect(message.path, isNull);
      expect(message.bytes, data);
    });
  });
}
