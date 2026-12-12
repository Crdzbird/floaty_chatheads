import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FloatyOptions', () {
    test('defaults match a bare show call', () {
      const options = FloatyOptions();
      expect(options.entryPoint, equals('overlayMain'));
      expect(options.size, equals(ContentSizePreset.card));
      expect(options.panelAnchor, equals(PanelAnchor.below));
      expect(options.entranceAnimation, equals(EntranceAnimation.none));
      expect(options.flag, equals(OverlayFlag.defaultFlag));
      expect(options.enableDrag, isTrue);
      expect(options.icon, equals(const FloatyIconOptions()));
      expect(options.readyTimeout, equals(const Duration(seconds: 10)));
      expect(options.keepEngineWarm, isNull);
    });

    test('equal fields give equal values and hash codes', () {
      final a = FloatyOptions(
        title: 'Chat',
        snap: const SnapConfig(edge: SnapEdge.left),
        theme: const ChatHeadTheme(badgeColor: 0xFFFF0000),
        icon: FloatyIconOptions(fps: int.parse('30')),
      );
      final b = FloatyOptions(
        title: 'Chat',
        snap: const SnapConfig(edge: SnapEdge.left),
        theme: const ChatHeadTheme(badgeColor: 0xFFFF0000),
        icon: FloatyIconOptions(fps: int.parse('30')),
      );
      expect(identical(a, b), isFalse);
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
    });

    test('any differing field breaks equality', () {
      const base = FloatyOptions();
      expect(base, isNot(equals(const FloatyOptions(title: 'x'))));
      expect(base, isNot(equals(const FloatyOptions(debugMode: true))));
      expect(base, isNot(equals(const FloatyOptions(contentWidth: 1))));
      expect(
        base,
        isNot(equals(const FloatyOptions(stayReadyInForeground: true))),
      );
      expect(
        base,
        isNot(
          equals(const FloatyOptions(keepEngineWarm: Duration(seconds: 1))),
        ),
      );
      expect(
        base,
        isNot(equals(const FloatyOptions(icon: FloatyIconOptions(fps: 1)))),
      );
    });

    test('copyWith replaces only the given fields', () {
      const base = FloatyOptions(title: 'Chat', debugMode: true);
      final copy = base.copyWith(
        size: ContentSizePreset.halfScreen,
        panelAnchor: PanelAnchor.auto,
        icon: const FloatyIconOptions(size: 64),
        stayReadyInForeground: true,
      );
      expect(copy.stayReadyInForeground, isTrue);
      expect(copy.title, equals('Chat'));
      expect(copy.debugMode, isTrue);
      expect(copy.size, equals(ContentSizePreset.halfScreen));
      expect(copy.panelAnchor, equals(PanelAnchor.auto));
      expect(copy.icon.size, equals(64));
      expect(base.copyWith(), equals(base));
    });
  });

  group('FloatyIconOptions', () {
    test('defaults match the legacy icon parameters', () {
      const icon = FloatyIconOptions();
      expect(icon.widget, isNull);
      expect(icon.animate, isFalse);
      expect(icon.loop, isFalse);
      expect(icon.fps, equals(24));
      expect(icon.size, equals(80));
      expect(icon.pixelRatio, equals(3));
      expect(icon.duration, equals(const Duration(seconds: 1)));
    });

    test('equality, hashCode and copyWith', () {
      const child = SizedBox();
      Widget builder(double t) => child;
      final a = FloatyIconOptions(widget: child, builder: builder);
      final b = FloatyIconOptions(widget: child, builder: builder);
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a.copyWith(), equals(a));
      final copy = a.copyWith(animate: true, loop: true);
      expect(copy, isNot(equals(a)));
      expect(copy.widget, same(child));
      expect(copy.animate && copy.loop, isTrue);
    });
  });
}
