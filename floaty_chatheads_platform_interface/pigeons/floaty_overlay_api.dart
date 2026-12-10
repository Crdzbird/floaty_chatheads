import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/src/generated/floaty_overlay_api.g.dart',
    dartPackageName: 'floaty_chatheads',
    kotlinOut:
        '../floaty_chatheads_android/android/src/main/kotlin/ni/devotion/floaty_chatheads/generated/overlay/FloatyOverlayApi.g.kt',
    kotlinOptions: KotlinOptions(
      package: 'ni.devotion.floaty_chatheads.generated.overlay',
      errorClassName: 'FloatyOverlayError',
    ),
    swiftOut:
        '../floaty_chatheads_ios/ios/floaty_chatheads_ios/Sources/floaty_chatheads_ios/FloatyOverlayApi.g.swift',
    swiftOptions: SwiftOptions(includeErrorClass: false),
  ),
)
/// The position of the chathead bubble, in logical pixels.
class OverlayPositionMessage {
  OverlayPositionMessage({required this.x, required this.y});

  /// Horizontal offset from the left edge of the screen.
  final double x;

  /// Vertical offset from the top edge of the screen.
  final double y;
}

/// Calls from Dart (the overlay isolate or the main app) into the native
/// overlay host.
@HostApi()
abstract class FloatyOverlayHostApi {
  /// Resizes the content panel to [width] x [height].
  void resizeContent(int width, int height);

  /// [flagIndex] is the `OverlayFlag` enum index.
  void updateFlag(int flagIndex);

  /// Closes the overlay.
  void closeOverlay();

  /// Returns the current position of the chathead bubble.
  OverlayPositionMessage getOverlayPosition();

  /// Updates the badge count from the overlay isolate.
  void updateBadgeFromOverlay(int count);

  /// Returns free-form debug information when debugMode is enabled, such as
  /// spring state, bounds and the Pigeon message log.
  Map<String?, Object?> getDebugInfo();
}

/// Chathead events sent from the native overlay host to the overlay isolate.
@FlutterApi()
abstract class FloatyOverlayFlutterApi {
  /// Called when the chathead [id] is tapped.
  @asyncCallback
  void onChatHeadTapped(String id);

  /// Called when the chathead [id] is closed.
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
