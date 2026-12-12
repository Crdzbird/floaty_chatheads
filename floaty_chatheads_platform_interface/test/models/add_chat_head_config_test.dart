import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('$AddChatHeadConfig', () {
    const create = AddChatHeadConfig.new;

    test('equal fields make equal configs', () {
      final a = create(id: 'a', iconAsset: 'a.png');
      final b = create(id: 'a', iconAsset: 'a.png');
      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
    });

    test('every field takes part in equality', () {
      final base = create(id: 'a', iconAsset: 'a.png');
      expect(base, isNot(equals(create(id: 'b', iconAsset: 'a.png'))));
      expect(base, isNot(equals(create(id: 'a', iconAsset: 'b.png'))));
      expect(
        base,
        isNot(
          equals(
            create(
              id: 'a',
              iconAsset: 'a.png',
              iconSource: const IconSource.asset('a.png'),
            ),
          ),
        ),
      );
      expect(
        base,
        isNot(equals(create(id: 'a', iconAsset: 'a.png', label: 'Ana'))),
      );
      expect(create(id: 'a', label: 'Ana').label, 'Ana');
      expect(base, isNot(equals(Object())));
    });
  });
}
