import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('$ChatHeadConfigResolver', () {
    test('contentSize uses the raw size without a preset', () {
      final size = ChatHeadConfigResolver.contentSize(
        const ChatHeadConfig(contentWidth: 120, contentHeight: 240),
      );
      expect(size.width, 120);
      expect(size.height, 240);
    });

    test('contentSize prefers the size preset', () {
      final size = ChatHeadConfigResolver.contentSize(
        const ChatHeadConfig(
          contentWidth: 120,
          contentHeight: 240,
          sizePreset: ContentSizePreset.compact,
        ),
      );
      expect(size.width, ContentSizePreset.compact.width);
      expect(size.height, ContentSizePreset.compact.height);
    });

    test('snap values fall back to the defaults', () {
      expect(ChatHeadConfigResolver.snapEdge(null), SnapEdge.both);
      expect(
        ChatHeadConfigResolver.snapMargin(null),
        ChatHeadConfigResolver.defaultSnapMargin,
      );
      expect(ChatHeadConfigResolver.persistPosition(null), isFalse);
    });

    test('snap values come from the config when set', () {
      const snap = SnapConfig(
        edge: SnapEdge.none,
        margin: 8,
        persistPosition: true,
      );
      expect(ChatHeadConfigResolver.snapEdge(snap), SnapEdge.none);
      expect(ChatHeadConfigResolver.snapMargin(snap), 8);
      expect(ChatHeadConfigResolver.persistPosition(snap), isTrue);
    });

    test('notificationVisibility falls back to public', () {
      expect(
        ChatHeadConfigResolver.notificationVisibility(null),
        NotificationVisibility.visibilityPublic,
      );
      expect(
        ChatHeadConfigResolver.notificationVisibility(
          const NotificationConfig(
            visibility: NotificationVisibility.visibilityPrivate,
          ),
        ),
        NotificationVisibility.visibilityPrivate,
      );
    });
  });
}
