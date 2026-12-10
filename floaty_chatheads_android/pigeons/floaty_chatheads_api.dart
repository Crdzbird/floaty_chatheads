import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/src/generated/floaty_chatheads_api.g.dart',
    dartPackageName: 'floaty_chatheads',
    kotlinOut:
        'android/src/main/kotlin/ni/devotion/floaty_chatheads/generated/FloatyChatheadsApi.g.kt',
    kotlinOptions: KotlinOptions(
      package: 'ni.devotion.floaty_chatheads.generated',
    ),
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

/// The type of source for an icon image.
enum IconSourceTypeMessage {
  /// Flutter asset path.
  asset,

  /// Network URL (downloaded on an IO thread).
  network,

  /// Raw image bytes.
  bytes,
}

/// Describes an icon image source with its type and data.
class IconSourceMessage {
  IconSourceMessage({required this.type, this.path, this.bytes});

  /// The type of source.
  final IconSourceTypeMessage type;

  /// Asset path (for [IconSourceTypeMessage.asset]) or
  /// URL (for [IconSourceTypeMessage.network]).
  final String? path;

  /// Raw image bytes (for [IconSourceTypeMessage.bytes]).
  final Uint8List? bytes;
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

  /// Panel opens above the bubble; the expanded bubble row snaps to the
  /// bottom of the screen.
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
    this.chatheadIconSource,
    this.closeIconSource,
    this.closeBackgroundSource,
    this.keepEngineWarmMs,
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

  /// Multi-source chathead icon (takes precedence over [chatheadIconAsset]).
  final IconSourceMessage? chatheadIconSource;

  /// Multi-source close icon (takes precedence over [closeIconAsset]).
  final IconSourceMessage? closeIconSource;

  /// Multi-source close background (takes precedence over [closeBackgroundAsset]).
  final IconSourceMessage? closeBackgroundSource;

  /// Body text for the foreground-service notification.
  final String? notificationDescription;

  /// How long, in milliseconds, to keep the overlay engine alive after the
  /// chathead closes so the next show of the same entry point is instant.
  /// Null or 0 destroys the engine on close.
  final int? keepEngineWarmMs;
}

class AddChatHeadConfig {
  AddChatHeadConfig({required this.id, this.iconAsset, this.iconSource});

  final String id;
  final String? iconAsset;

  /// Multi-source icon (takes precedence over [iconAsset]).
  final IconSourceMessage? iconSource;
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
  /// Bitmap creation from [rgbaBytes] runs off the main thread
  /// (Dispatchers.Default). The view is invalidated on main after
  /// the bitmap is ready.
  @TaskQueue(type: TaskQueueType.serialBackgroundThread)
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

  /// Replaces the chathead icon with a looping animation: [frames] are raw
  /// RGBA images of [width] x [height], shown every [frameIntervalMs]
  /// milliseconds until the icon changes or the chathead closes.
  @TaskQueue(type: TaskQueueType.serialBackgroundThread)
  void setChatHeadIconLoop(
    String id,
    List<Uint8List> frames,
    int width,
    int height,
    int frameIntervalMs,
  );
}

@HostApi()
abstract class FloatyOverlayHostApi {
  void resizeContent(int width, int height);

  /// [flagIndex] is the `OverlayFlag` enum index (standard-codec safe).
  void updateFlag(int flagIndex);

  void closeOverlay();

  /// Returns the overlay position as `{'x': double, 'y': double}`.
  ///
  /// CONTRACT: overlay-channel methods must use only standard-codec
  /// types, because the overlay isolate decodes replies with the codec from
  /// floaty_chatheads/pigeons/floaty_chatheads_overlay_api.dart, which
  /// assigns different tags to custom classes/enums.
  Map<String?, Object?> getOverlayPosition();

  /// Updates the badge count from the overlay isolate.
  void updateBadgeFromOverlay(int count);

  /// Returns debug information when debugMode is enabled.
  Map<String?, Object?> getDebugInfo();
}

@FlutterApi()
abstract class FloatyOverlayFlutterApi {
  @asyncCallback
  void onChatHeadTapped(String id);

  @asyncCallback
  void onChatHeadClosed(String id);

  /// Called when the content panel is expanded.
  @asyncCallback
  void onChatHeadExpanded(String id);

  /// Called when the content panel is collapsed.
  @asyncCallback
  void onChatHeadCollapsed(String id);

  /// Called when the user starts dragging the chathead.
  @asyncCallback
  void onChatHeadDragStart(String id, double x, double y);

  /// Called when the user stops dragging the chathead.
  @asyncCallback
  void onChatHeadDragEnd(String id, double x, double y);
}
