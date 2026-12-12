import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/src/generated/floaty_chatheads_api.g.dart',
    dartPackageName: 'floaty_chatheads',
    swiftOut:
        'ios/floaty_chatheads_ios/Sources/floaty_chatheads_ios/FloatyChatheadsApi.g.swift',
    swiftOptions: SwiftOptions(),
  ),
)
enum OverlayFlagMessage { defaultFlag, clickThrough, focusPointer }

enum NotificationVisibilityMessage {
  visibilityPublic,
  visibilitySecret,
  visibilityPrivate,
}

/// Which screen edge(s) the chathead snaps to after being released.
enum SnapEdgeMessage {
  /// Snap to the nearest horizontal edge (left or right). Default.
  both,

  /// Always snap to the left edge.
  left,

  /// Always snap to the right edge.
  right,

  /// No snapping: the bubble stays where the user releases it.
  none,
}

/// Animation style used when the chathead first appears on screen.
enum EntranceAnimationMessage {
  /// No entrance animation: the bubble appears at its initial position.
  none,

  /// Bubble pops in with a scale spring (default).
  pop,

  /// Bubble slides in from the nearest edge.
  slideFromEdge,

  /// Bubble fades in.
  fade,
}

/// Where the expanded content panel is anchored relative to the bubble.
enum PanelAnchorMessage {
  /// Panel opens below the bubble (default).
  below,

  /// Panel opens above the bubble.
  above,

  /// Below when there is room on screen, otherwise above. Resolved once
  /// each time the panel expands.
  auto,
}

/// Theming configuration for the chathead.
///
/// All color values are ARGB integers.
class ChatHeadThemeMessage {
  ChatHeadThemeMessage({
    this.badgeColor,
    this.badgeTextColor,
    this.bubbleBorderColor,
    this.bubbleBorderWidth,
    this.bubbleShadowColor,
    this.closeTintColor,
    this.overlayPalette,
  });

  final int? badgeColor;
  final int? badgeTextColor;
  final int? bubbleBorderColor;
  final double? bubbleBorderWidth;
  final int? bubbleShadowColor;
  final int? closeTintColor;

  /// Color palette forwarded to the overlay isolate.
  /// Keys: primary, secondary, surface, background, onPrimary, etc.
  final Map<String?, int?>? overlayPalette;
}

/// Text that VoiceOver reads for the chathead. A null field keeps the
/// built-in text.
class ChatHeadSemanticsMessage {
  ChatHeadSemanticsMessage({
    this.label,
    this.hint,
    this.badge,
    this.expandAction,
    this.collapseAction,
    this.closeAction,
    this.closeTarget,
    this.panel,
    this.expandedAnnouncement,
    this.collapsedAnnouncement,
    this.dragAnnouncement,
    this.closeTargetAnnouncement,
    this.panelHiddenAnnouncement,
  });

  final String? label;
  final String? hint;

  /// Badge text with `{count}` standing for the badge count.
  final String? badge;
  final String? expandAction;
  final String? collapseAction;
  final String? closeAction;
  final String? closeTarget;
  final String? panel;
  final String? expandedAnnouncement;
  final String? collapsedAnnouncement;
  final String? dragAnnouncement;
  final String? closeTargetAnnouncement;
  final String? panelHiddenAnnouncement;
}

class ChatHeadConfig {
  ChatHeadConfig({
    required this.entryPoint,
    this.entryPointLibrary,
    this.contentWidth,
    this.contentHeight,
    this.chatheadIconAsset,
    this.closeIconAsset,
    this.closeBackgroundAsset,
    this.notificationTitle,
    this.notificationIconAsset,
    required this.flag,
    required this.enableDrag,
    required this.notificationVisibility,
    required this.snapEdge,
    required this.snapMargin,
    required this.persistPosition,
    required this.entranceAnimation,
    required this.panelAnchor,
    this.theme,
    required this.debugMode,
    required this.autoLaunchOnBackground,
    required this.persistOnAppClose,
    this.keepEngineWarmMs,
    this.semantics,
  });

  final String entryPoint;

  /// Library URI of [entryPoint] (`package:my_app/overlay.dart`).
  /// Null means the app's root library.
  final String? entryPointLibrary;
  final int? contentWidth;
  final int? contentHeight;
  final String? chatheadIconAsset;
  final String? closeIconAsset;
  final String? closeBackgroundAsset;
  final String? notificationTitle;
  final String? notificationIconAsset;
  final OverlayFlagMessage flag;
  final bool enableDrag;
  final NotificationVisibilityMessage notificationVisibility;

  /// Which screen edge(s) the chathead snaps to.
  final SnapEdgeMessage snapEdge;

  /// Margin (in dp) from the screen edge when snapped.
  /// Negative values mean the bubble overlaps the edge (partially hidden).
  final double snapMargin;

  /// Whether to save and restore the chathead position across sessions.
  final bool persistPosition;

  /// The entrance animation when the chathead first appears.
  final EntranceAnimationMessage entranceAnimation;

  /// Where the expanded content panel opens relative to the bubble.
  final PanelAnchorMessage panelAnchor;

  /// Optional theme configuration.
  final ChatHeadThemeMessage? theme;

  /// Whether to enable the debug overlay inspector.
  final bool debugMode;

  /// Whether the chathead automatically appears when the app goes to background.
  final bool autoLaunchOnBackground;

  /// Whether the chathead overlay survives after the main app is killed.
  final bool persistOnAppClose;

  /// How long, in milliseconds, to keep the overlay engine alive after the
  /// chathead closes so the next show of the same entry point is instant.
  /// Null or 0 destroys the engine on close.
  final int? keepEngineWarmMs;

  /// Optional VoiceOver text.
  final ChatHeadSemanticsMessage? semantics;
}

class AddChatHeadConfig {
  AddChatHeadConfig({required this.id, this.iconAsset, this.label});

  final String id;
  final String? iconAsset;

  /// Label of this bubble. Unused on iOS, which shows a single bubble.
  final String? label;
}

@HostApi()
abstract class FloatyHostApi {
  bool checkPermission();

  @asyncCallback
  bool requestPermission();

  @asyncCallback
  void showChatHead(ChatHeadConfig config);

  void closeChatHead();

  bool isChatHeadActive();

  @asyncCallback
  void addChatHead(AddChatHeadConfig config);

  void removeChatHead(String id);

  /// Updates the badge count on the chathead bubble.
  /// Pass 0 to hide the badge.
  void updateBadge(int count);

  /// Programmatically expands the chathead to show its content panel.
  void expandChatHead();

  /// Programmatically collapses the chathead content panel.
  void collapseChatHead();

  /// Updates the chathead icon with raw RGBA pixel data.
  ///
  /// On iOS the chathead is already a Flutter view, so this is a
  /// no-op placeholder for API symmetry. The Dart-side
  /// [AnimatedWidgetIcon] renders directly via the overlay engine.
  void updateChatHeadIcon(
    String id,
    Uint8List rgbaBytes,
    int width,
    int height,
  );

  /// Starts an overlay engine for [entryPoint] ahead of `showChatHead`, so
  /// the next show skips engine startup. Does nothing when an engine for
  /// that entry point is already running.
  void prewarmEngine(String entryPoint, String? entryPointLibrary);
}
