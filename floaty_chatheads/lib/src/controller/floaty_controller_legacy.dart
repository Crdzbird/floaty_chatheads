part of '../floaty_controller.dart';

/// The deprecated per-option getters of [FloatyController].
base mixin _FloatyControllerLegacy on _FloatyControllerOptions {
  /// Dart entry-point function for the overlay isolate.
  @Deprecated('Use options.entryPoint. Removed in 4.0.0.')
  String get entryPoint => options.entryPoint;

  /// Library URI of [entryPoint].
  @Deprecated('Use options.entryPointLibrary. Removed in 4.0.0.')
  String? get entryPointLibrary => options.entryPointLibrary;

  /// Content panel width in dp/pt.
  @Deprecated('Use options.contentWidth. Removed in 4.0.0.')
  int? get contentWidth => options.contentWidth;

  /// Content panel height in dp/pt.
  @Deprecated('Use options.contentHeight. Removed in 4.0.0.')
  int? get contentHeight => options.contentHeight;

  /// Named size preset.
  @Deprecated('Use options.size. Removed in 4.0.0.')
  ContentSizePreset? get sizePreset => options.size;

  /// Theming configuration (Android).
  @Deprecated('Use options.theme. Removed in 4.0.0.')
  ChatHeadTheme? get theme => options.theme;

  /// Window behavior flag.
  @Deprecated('Use options.flag. Removed in 4.0.0.')
  OverlayFlag get flag => options.flag;

  /// Whether the bubble is draggable.
  @Deprecated('Use options.enableDrag. Removed in 4.0.0.')
  bool get enableDrag => options.enableDrag;

  /// Entry animation variant (Android).
  @Deprecated('Use options.entranceAnimation. Removed in 4.0.0.')
  EntranceAnimation get entranceAnimation => options.entranceAnimation;

  /// Where the expanded content panel opens relative to the bubble.
  @Deprecated('Use options.panelAnchor. Removed in 4.0.0.')
  PanelAnchor get panelAnchor => options.panelAnchor;

  /// Whether the chathead shows when the app goes to the background.
  @Deprecated('Use options.autoLaunchOnBackground. Removed in 4.0.0.')
  bool get autoLaunchOnBackground => options.autoLaunchOnBackground;

  /// Whether the chathead stays after the app is closed.
  @Deprecated('Use options.persistOnAppClose. Removed in 4.0.0.')
  bool get persistOnAppClose => options.persistOnAppClose;

  /// Whether the native debug inspector is enabled (Android).
  @Deprecated('Use options.debugMode. Removed in 4.0.0.')
  bool get debugMode => options.debugMode;

  /// Grouped asset configuration.
  @Deprecated('Use options.assets. Removed in 4.0.0.')
  ChatHeadAssets? get assets => options.assets;

  /// Grouped notification configuration.
  @Deprecated('Use options.notification. Removed in 4.0.0.')
  NotificationConfig? get notification => options.notification;

  /// Grouped snap-behavior configuration.
  @Deprecated('Use options.snap. Removed in 4.0.0.')
  SnapConfig? get snap => options.snap;
}
