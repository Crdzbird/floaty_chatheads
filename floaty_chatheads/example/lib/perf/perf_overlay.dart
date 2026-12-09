import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:flutter/widgets.dart';

/// Entry point of the overlay used by `integration_test/perf_test.dart`.
@pragma('vm:entry-point')
void perfOverlayMain() => PerfOverlayEcho.run();

/// Second entry point, so alternating shows force a new engine.
@pragma('vm:entry-point')
void perfOverlayAltMain() => PerfOverlayEcho.run();

/// Answers the benchmark messages sent by the main app.
final class PerfOverlayEcho {
  PerfOverlayEcho._();

  /// Library URI that holds [perfOverlayMain].
  static const library =
      'package:floaty_chatheads_example/perf/perf_overlay.dart';

  /// Runs the overlay and wires the benchmark replies.
  static void run() {
    FloatyOverlayApp.run(const ColoredBox(color: Color(0xFF00897B)));
    FloatyOverlay.onData.listen(onData);
    FloatyOverlay.onExpanded.listen((_) => report('expanded'));
    FloatyOverlay.onCollapsed.listen((_) => report('collapsed'));
  }

  /// Echoes every `perf` message back to the main app, or closes the
  /// overlay from its own side when asked to.
  static Future<void> onData(Object? message) async {
    if (message is! Map || message['perf'] == null) return;
    if (message['perf'] == 'close') {
      await FloatyOverlay.closeOverlay();
      return;
    }
    await FloatyOverlay.shareData(message);
  }

  /// Tells the main app that the panel reached the [kind] state.
  static Future<void> report(String kind) =>
      FloatyOverlay.shareData({'perf': kind});
}
