import 'package:floaty_chatheads_android/src/overlay_position_mapper.dart';
import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('OverlayPositionMapper', () {
    test('converts integer coordinates to doubles', () {
      final position = <String?, Object?>{'x': 3, 'y': -4}.toOverlayPosition();

      expect(position, const OverlayPosition(x: 3, y: -4));
    });

    test('keeps fractional coordinates', () {
      final position = <String?, Object?>{
        'x': 1.25,
        'y': 2.5,
      }.toOverlayPosition();

      expect(position, const OverlayPosition(x: 1.25, y: 2.5));
    });

    test('throws when a coordinate is missing', () {
      expect(
        () => <String?, Object?>{'x': 1}.toOverlayPosition(),
        throwsA(isA<TypeError>()),
      );
    });
  });
}
