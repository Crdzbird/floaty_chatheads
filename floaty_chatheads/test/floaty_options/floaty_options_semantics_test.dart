import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:floaty_chatheads/testing.dart';
import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/reset_floaty.dart';

const _semantics = ChatHeadSemantics(
  label: 'Support chat',
  hint: 'Double tap to open',
  badge: '{count} unread',
  expandedAnnouncement: 'Support opened',
);

const _options = FloatyOptions(entryPoint: 'chat', semantics: _semantics);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('FloatyOptions.semantics', () {
    late FakeFloatyPlatform fake;

    setUp(() {
      fake = FakeFloatyPlatform();
      FloatyChatheadsPlatform.instance = fake;
    });

    tearDown(resetFloaty);

    test('defaults to null', () {
      expect(const FloatyOptions().semantics, isNull);
    });

    test('takes part in equality and hashCode', () {
      final other = FloatyOptions(
        entryPoint: 'chat',
        semantics: ChatHeadSemantics(
          label: ['Support', 'chat'].join(' '),
          hint: 'Double tap to open',
          badge: '{count} unread',
          expandedAnnouncement: 'Support opened',
        ),
      );
      expect(identical(other.semantics, _semantics), isFalse);
      expect(other, equals(_options));
      expect(other.hashCode, equals(_options.hashCode));
      expect(_options, isNot(equals(const FloatyOptions(entryPoint: 'chat'))));
    });

    test('copyWith replaces or keeps semantics', () {
      const replaced = ChatHeadSemantics(label: 'Ana');
      expect(_options.copyWith().semantics, equals(_semantics));
      expect(_options.copyWith(title: 'x').semantics, equals(_semantics));
      expect(
        _options.copyWith(semantics: replaced).semantics,
        equals(replaced),
      );
    });

    test('showWith passes semantics into the ChatHeadConfig', () async {
      expect(await Floaty.showWith(_options), isTrue);
      expect(fake.lastConfig?.semantics, equals(_semantics));
    });

    test('showWith without semantics sends null', () async {
      await Floaty.showWith();
      expect(fake.lastConfig?.semantics, isNull);
    });

    test('toggleWith passes semantics into the ChatHeadConfig', () async {
      expect(await Floaty.toggleWith(_options), isTrue);
      expect(fake.lastConfig?.semantics, equals(_semantics));
    });

    test('FloatyController passes semantics into the ChatHeadConfig', () async {
      final controller = FloatyController(options: _options);
      expect(await controller.show(), isTrue);
      expect(fake.lastConfig?.semantics, equals(_semantics));
      controller.dispose();
    });
  });
}
