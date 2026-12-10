import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart'
    show OverlayPosition;
import 'package:floaty_chatheads_platform_interface/overlay_api.dart';

/// Calls from the overlay isolate into the native overlay host.
final class FloatyOverlayHost {
  FloatyOverlayHost._();

  /// The generated Pigeon host API.
  static final FloatyOverlayHostApi api = FloatyOverlayHostApi();

  /// Reads the overlay position from the typed Pigeon reply.
  static Future<OverlayPosition> position() async =>
      (await api.getOverlayPosition()).toOverlayPosition();

  /// Reads the native debug information with string keys.
  static Future<Map<String, Object?>> debugInfo() async {
    final raw = await api.getDebugInfo();
    return raw.map((k, v) => MapEntry(k?.toString() ?? '', v));
  }
}
