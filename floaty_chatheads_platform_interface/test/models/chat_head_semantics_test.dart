import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

ChatHeadSemantics _full({String suffix = ''}) => ChatHeadSemantics(
  label: 'label$suffix',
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
  closeTargetAnnouncement: 'target shown',
  panelHiddenAnnouncement: 'hidden',
);

void main() {
  group('$ChatHeadSemantics', () {
    test('every field defaults to null', () {
      const semantics = ChatHeadSemantics();
      expect(semantics.label, isNull);
      expect(semantics.badge, isNull);
      expect(semantics.closeTarget, isNull);
      expect(semantics.panelHiddenAnnouncement, isNull);
    });

    test('stores every field', () {
      final semantics = _full();
      expect(semantics.label, 'label');
      expect(semantics.hint, 'hint');
      expect(semantics.badge, '{count} unread');
      expect(semantics.expandAction, 'expand');
      expect(semantics.collapseAction, 'collapse');
      expect(semantics.closeAction, 'close');
      expect(semantics.closeTarget, 'target');
      expect(semantics.panel, 'panel');
      expect(semantics.expandedAnnouncement, 'expanded');
      expect(semantics.collapsedAnnouncement, 'collapsed');
      expect(semantics.dragAnnouncement, 'drag');
      expect(semantics.closeTargetAnnouncement, 'target shown');
      expect(semantics.panelHiddenAnnouncement, 'hidden');
    });

    test('equal fields make equal values', () {
      expect(_full(), equals(_full()));
      expect(_full().hashCode, _full().hashCode);
      expect(_full(), isNot(equals(_full(suffix: '2'))));
      expect(
        const ChatHeadSemantics(panel: 'a'),
        isNot(equals(const ChatHeadSemantics(panel: 'b'))),
      );
      expect(_full(), isNot(equals(Object())));
    });

    test('names the count placeholder', () {
      expect(ChatHeadSemantics.countPlaceholder, '{count}');
    });

    test('takes part in config equality', () {
      const a = ChatHeadConfig(semantics: ChatHeadSemantics(label: 'a'));
      const b = ChatHeadConfig(semantics: ChatHeadSemantics(label: 'b'));
      expect(a.semantics?.label, 'a');
      expect(a, isNot(equals(b)));
      expect(const ChatHeadConfig().semantics, isNull);
    });
  });
}
