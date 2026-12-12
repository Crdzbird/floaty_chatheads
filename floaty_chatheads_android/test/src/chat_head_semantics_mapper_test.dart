import 'package:floaty_chatheads_android/src/chat_head_semantics_mapper.dart';
import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ChatHeadSemanticsMapper', () {
    test('copies every field', () {
      final message = const ChatHeadSemantics(
        label: 'label',
        hint: 'hint',
        badge: '{count} unread',
        expandAction: 'expand',
        collapseAction: 'collapse',
        closeAction: 'close',
        closeTarget: 'target',
        panel: 'panel',
        expandedAnnouncement: 'expanded',
        collapsedAnnouncement: 'collapsed',
        dragAnnouncement: 'drag',
        closeTargetAnnouncement: 'target visible',
        panelHiddenAnnouncement: 'hidden',
      ).toPigeonSemantics();

      expect(message.label, 'label');
      expect(message.hint, 'hint');
      expect(message.badge, '{count} unread');
      expect(message.expandAction, 'expand');
      expect(message.collapseAction, 'collapse');
      expect(message.closeAction, 'close');
      expect(message.closeTarget, 'target');
      expect(message.panel, 'panel');
      expect(message.expandedAnnouncement, 'expanded');
      expect(message.collapsedAnnouncement, 'collapsed');
      expect(message.dragAnnouncement, 'drag');
      expect(message.closeTargetAnnouncement, 'target visible');
      expect(message.panelHiddenAnnouncement, 'hidden');
    });

    test('leaves unset fields null', () {
      final message = const ChatHeadSemantics().toPigeonSemantics();

      expect(message.label, isNull);
      expect(message.badge, isNull);
      expect(message.panelHiddenAnnouncement, isNull);
    });
  });
}
