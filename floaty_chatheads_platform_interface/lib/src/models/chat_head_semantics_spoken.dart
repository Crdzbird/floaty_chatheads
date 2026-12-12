part of 'chat_head_semantics.dart';

/// Close target, panel and announcement text of [ChatHeadSemantics].
@immutable
abstract class _ChatHeadSemanticsSpoken {
  const _ChatHeadSemanticsSpoken({
    this.closeTarget,
    this.panel,
    this.expandedAnnouncement,
    this.collapsedAnnouncement,
    this.dragAnnouncement,
    this.closeTargetAnnouncement,
    this.panelHiddenAnnouncement,
  });

  /// Label of the close target while dragging (Android). Defaults to
  /// `Close target. Drop here to dismiss.`
  final String? closeTarget;

  /// Label of the expanded content panel (Android). Defaults to
  /// `Chat content panel`.
  final String? panel;

  /// Announced when the panel expands. Defaults to `Chat expanded`.
  final String? expandedAnnouncement;

  /// Announced when the panel collapses. Defaults to `Chat collapsed`.
  final String? collapsedAnnouncement;

  /// Announced when a drag starts (Android). Defaults to
  /// `Dragging chat bubble`.
  final String? dragAnnouncement;

  /// Announced when the close target appears (Android). Defaults to
  /// `Close target visible`.
  final String? closeTargetAnnouncement;

  /// Announced when the panel hides (Android). Defaults to
  /// `Content panel hidden`.
  final String? panelHiddenAnnouncement;
}
