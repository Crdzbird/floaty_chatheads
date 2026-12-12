import 'package:flutter/foundation.dart' show immutable, listEquals;

part 'chat_head_semantics_props.dart';
part 'chat_head_semantics_spoken.dart';

/// {@template chat_head_semantics}
/// Text that TalkBack and VoiceOver read for the chathead.
///
/// Every field is optional. A `null` field keeps the platform's built-in
/// English text, so apps only set what they want to change or translate.
/// {@endtemplate}
@immutable
final class ChatHeadSemantics extends _ChatHeadSemanticsSpoken {
  /// {@macro chat_head_semantics}
  const factory ChatHeadSemantics({
    String? label,
    String? hint,
    String? badge,
    String? expandAction,
    String? collapseAction,
    String? closeAction,
    String? closeTarget,
    String? panel,
    String? expandedAnnouncement,
    String? collapsedAnnouncement,
    String? dragAnnouncement,
    String? closeTargetAnnouncement,
    String? panelHiddenAnnouncement,
  }) = ChatHeadSemantics._;

  const ChatHeadSemantics._({
    this.label,
    this.hint,
    this.badge,
    this.expandAction,
    this.collapseAction,
    this.closeAction,
    super.closeTarget,
    super.panel,
    super.expandedAnnouncement,
    super.collapsedAnnouncement,
    super.dragAnnouncement,
    super.closeTargetAnnouncement,
    super.panelHiddenAnnouncement,
  });

  /// Placeholder in [badge] that is replaced with the badge count.
  static const String countPlaceholder = '{count}';

  /// Label of the bubble, for example `Support chat`.
  ///
  /// Defaults to `Chat bubble`.
  final String? label;

  /// Hint read after the label, for example `Double tap to open`.
  ///
  /// Defaults to no hint.
  final String? hint;

  /// Text read for the badge, with [countPlaceholder] standing for the
  /// count, for example `{count} unread`.
  ///
  /// Defaults to `{count} new messages` on Android and
  /// `{count} notifications` on iOS.
  final String? badge;

  /// Name of the action that expands the bubble. Defaults to `Expand chat`.
  final String? expandAction;

  /// Name of the action that collapses the panel. Defaults to
  /// `Collapse chat`.
  final String? collapseAction;

  /// Name of the action that closes the bubble. Defaults to
  /// `Close chat bubble`.
  final String? closeAction;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChatHeadSemantics && listEquals(other._props, _props);

  @override
  int get hashCode => Object.hashAll(_props);
}
