import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('grouped config equality', () {
    test('$ChatHeadAssets compares every icon', () {
      const create = ChatHeadAssets.new;
      const defaults = ChatHeadAssets.defaults;
      const a = IconSource.asset('a.png');
      const b = IconSource.asset('b.png');
      expect(defaults(), equals(defaults()));
      expect(defaults().hashCode, defaults().hashCode);
      final base = create(icon: a, closeIcon: a, closeBackground: a);
      expect(
        base,
        isNot(equals(create(icon: b, closeIcon: a, closeBackground: a))),
      );
      expect(
        base,
        isNot(equals(create(icon: a, closeIcon: b, closeBackground: a))),
      );
      expect(
        base,
        isNot(equals(create(icon: a, closeIcon: a, closeBackground: b))),
      );
      expect(base, isNot(equals(Object())));
    });

    test('$NotificationConfig compares every field', () {
      const create = NotificationConfig.new;
      final base = create(title: 't', description: 'd', iconAsset: 'i');
      expect(
        base,
        equals(create(title: 't', description: 'd', iconAsset: 'i')),
      );
      expect(
        base.hashCode,
        create(title: 't', description: 'd', iconAsset: 'i').hashCode,
      );
      expect(
        base,
        isNot(equals(create(title: 'x', description: 'd', iconAsset: 'i'))),
      );
      expect(
        base,
        isNot(equals(create(title: 't', description: 'x', iconAsset: 'i'))),
      );
      expect(
        base,
        isNot(equals(create(title: 't', description: 'd', iconAsset: 'x'))),
      );
      expect(
        base,
        isNot(
          equals(
            create(
              title: 't',
              description: 'd',
              iconAsset: 'i',
              visibility: NotificationVisibility.visibilitySecret,
            ),
          ),
        ),
      );
      expect(base, isNot(equals(Object())));
    });

    test('$SnapConfig compares every field', () {
      const create = SnapConfig.new;
      expect(create(), equals(create()));
      expect(create().hashCode, create().hashCode);
      expect(create(), isNot(equals(create(edge: SnapEdge.left))));
      expect(create(), isNot(equals(create(margin: 0))));
      expect(create(), isNot(equals(create(persistPosition: true))));
      expect(create(), isNot(equals(Object())));
    });
  });
}
