import 'package:floaty_chatheads/floaty_chatheads.dart';

/// Custom TalkBack and VoiceOver text of the accessibility example.
///
/// Every field replaces one built-in English string; the `{count}`
/// placeholder in the badge text is replaced with the badge count.
const accessibilitySemantics = ChatHeadSemantics(
  label: 'Support chat',
  hint: 'Double tap to open the conversation',
  badge: '{count} unread messages',
  expandAction: 'Open support chat',
  collapseAction: 'Minimize support chat',
  closeAction: 'Dismiss support chat',
  closeTarget: 'Dismiss area. Release to close the support chat.',
  panel: 'Support conversation',
  expandedAnnouncement: 'Support chat opened',
  collapsedAnnouncement: 'Support chat minimized',
  dragAnnouncement: 'Moving support chat',
  closeTargetAnnouncement: 'Dismiss area visible',
  panelHiddenAnnouncement: 'Support conversation hidden',
);
