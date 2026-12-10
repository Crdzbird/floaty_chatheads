import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('$OverlayPosition', () {
    const create = OverlayPosition.new;

    test('equal coordinates make equal positions', () {
      final a = create(x: 1, y: 2);
      final b = create(x: 1, y: 2);
      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
    });

    test('both coordinates take part in equality', () {
      final base = create(x: 1, y: 2);
      expect(base, isNot(equals(create(x: 3, y: 2))));
      expect(base, isNot(equals(create(x: 1, y: 3))));
      expect(base, isNot(equals(Object())));
    });
  });
}
