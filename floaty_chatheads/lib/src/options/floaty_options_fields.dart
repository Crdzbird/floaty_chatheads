part of '../floaty_options.dart';

/// The fields of [FloatyOptions].
@immutable
abstract base class _FloatyOptionsFields {
  const new({
    this.entryPoint = 'overlayMain',
    this.entryPointLibrary,
    this.title,
    this.size = ContentSizePreset.card,
    this.contentWidth,
    this.contentHeight,
    this.panelAnchor = PanelAnchor.below,
    this.entranceAnimation = EntranceAnimation.none,
    this.flag = OverlayFlag.defaultFlag,
    this.enableDrag = true,
    this.theme,
    this.semantics,
    this.snap,
    this.assets,
    this.notification,
    this.icon = const FloatyIconOptions(),
    this.autoLaunchOnBackground = false,
    this.persistOnAppClose = false,
    this.stayReadyInForeground = false,
    this.debugMode = false,
    this.readyTimeout = const Duration(seconds: 10),
    this.keepEngineWarm,
  });

  /// Name of the `@pragma('vm:entry-point')` overlay function.
  final String entryPoint;

  /// Library URI of [entryPoint] when it lives outside `main.dart`.
  final String? entryPointLibrary;

  /// Notification title; shorthand for [notification], which wins.
  final String? title;

  /// Named panel size; ignored when [contentWidth] or [contentHeight] is set.
  final ContentSizePreset? size;

  /// Exact panel width in dp/pt.
  final int? contentWidth;

  /// Exact panel height in dp/pt.
  final int? contentHeight;

  /// Where the expanded panel opens relative to the bubble.
  final PanelAnchor panelAnchor;

  /// Entry animation of the bubble (Android).
  final EntranceAnimation entranceAnimation;

  /// Window behavior flag.
  final OverlayFlag flag;

  /// Whether the bubble can be dragged.
  final bool enableDrag;

  /// Colors of the bubble, badge and overlay palette.
  final ChatHeadTheme? theme;

  /// TalkBack and VoiceOver text of the chathead; `null` keeps the
  /// built-in English text.
  final ChatHeadSemantics? semantics;

  /// Snap-to-edge behavior.
  final SnapConfig? snap;

  /// Image icons, used when [icon] sets no widget.
  final ChatHeadAssets? assets;

  /// Foreground service notification (Android).
  final NotificationConfig? notification;

  /// Widget icons of the bubble and the close target.
  final FloatyIconOptions icon;

  /// Whether the chathead shows when the app goes to the background.
  final bool autoLaunchOnBackground;

  /// Whether the chathead stays after the app is closed.
  final bool persistOnAppClose;

  /// With [autoLaunchOnBackground], whether the service keeps running while
  /// the app is in the foreground, so the chathead also shows when the app
  /// is closed from the foreground (Android).
  final bool stayReadyInForeground;

  /// Whether the native debug inspector is enabled (Android).
  final bool debugMode;

  /// How long to wait for the overlay engine to report ready.
  final Duration readyTimeout;

  /// How long the overlay engine stays warm after close; `null` disposes it.
  final Duration? keepEngineWarm;
}
