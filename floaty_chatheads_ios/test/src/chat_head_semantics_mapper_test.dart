import 'package:floaty_chatheads_ios/src/chat_head_config_mapper.dart';
import 'package:floaty_chatheads_ios/src/chat_head_semantics_mapper.dart';
import 'package:floaty_chatheads_ios/src/generated/floaty_chatheads_api.g.dart'
    as pigeon;
import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ChatHeadSemanticsMapper', () {
    test('forwards every field', () {
      const semantics = ChatHeadSemantics(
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
        closeTargetAnnouncement: 'target shown',
        panelHiddenAnnouncement: 'panel hidden',
      );
      expect(
        semantics.toPigeonSemantics(),
        pigeon.ChatHeadSemanticsMessage(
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
          closeTargetAnnouncement: 'target shown',
          panelHiddenAnnouncement: 'panel hidden',
        ),
      );
    });

    test('leaves unset fields null', () {
      expect(
        const ChatHeadSemantics().toPigeonSemantics(),
        pigeon.ChatHeadSemanticsMessage(),
      );
    });

    test('is sent with the config only when set', () {
      expect(const ChatHeadConfig().toPigeonConfig().semantics, isNull);
      expect(
        const ChatHeadConfig(
          semantics: ChatHeadSemantics(label: 'Support'),
        ).toPigeonConfig().semantics,
        pigeon.ChatHeadSemanticsMessage(label: 'Support'),
      );
    });
  });
}
