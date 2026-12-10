import 'dart:typed_data';

import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('IconSource equality', () {
    const asset = IconSource.asset;
    const network = IconSource.network;

    test('asset sources compare by path', () {
      expect(asset('a.png'), equals(asset('a.png')));
      expect(asset('a.png').hashCode, asset('a.png').hashCode);
      expect(asset('a.png'), isNot(equals(asset('b.png'))));
      expect(asset('a.png'), isNot(equals(network('a.png'))));
    });

    test('network sources compare by url', () {
      expect(network('https://a'), equals(network('https://a')));
      expect(network('https://a').hashCode, network('https://a').hashCode);
      expect(network('https://a'), isNot(equals(network('https://b'))));
      expect(network('https://a'), isNot(equals(asset('https://a'))));
    });

    test('bytes sources compare by content', () {
      final a = IconSource.bytes(Uint8List.fromList([1, 2]));
      final b = IconSource.bytes(Uint8List.fromList([1, 2]));
      final c = IconSource.bytes(Uint8List.fromList([2, 1]));
      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(equals(c)));
      expect(a, isNot(equals(asset('a.png'))));
    });
  });
}
