import 'package:floaty_chatheads_ios/src/generated/floaty_chatheads_api.g.dart'
    as pigeon;
import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';

/// Converts a platform-interface [ChatHeadSemantics] to its Pigeon message.
extension ChatHeadSemanticsMapper on ChatHeadSemantics {
  /// Returns the [pigeon.ChatHeadSemanticsMessage] that mirrors these
  /// semantics.
  pigeon.ChatHeadSemanticsMessage toPigeonSemantics() {
    return pigeon.ChatHeadSemanticsMessage(
      label: label,
      hint: hint,
      badge: badge,
      expandAction: expandAction,
      collapseAction: collapseAction,
      closeAction: closeAction,
      closeTarget: closeTarget,
      panel: panel,
      expandedAnnouncement: expandedAnnouncement,
      collapsedAnnouncement: collapsedAnnouncement,
      dragAnnouncement: dragAnnouncement,
      closeTargetAnnouncement: closeTargetAnnouncement,
      panelHiddenAnnouncement: panelHiddenAnnouncement,
    );
  }
}
