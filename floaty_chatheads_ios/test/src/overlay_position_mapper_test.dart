import 'package:floaty_chatheads_ios/src/overlay_position_mapper.dart';
import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('OverlayPositionMapper', () {
    test('converts integer coordinates to doubles', () {
      final position = <String?, Object?>{'x': 12, 'y': -4}.toOverlayPosition();
      expect(position, const OverlayPosition(x: 12, y: -4));
      expect(position.x, isA<double>());
    });

    test('keeps fractional coordinates', () {
      final position = <String?, Object?>{
        'x': 1.5,
        'y': 2.25,
      }.toOverlayPosition();
      expect(position.x, 1.5);
      expect(position.y, 2.25);
    });

    test('throws when a coordinate is missing', () {
      expect(
        () => <String?, Object?>{'x': 1}.toOverlayPosition(),
        throwsA(isA<TypeError>()),
      );
    });
  });
}
