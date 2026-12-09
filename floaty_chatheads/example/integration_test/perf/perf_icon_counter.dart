import 'package:flutter/widgets.dart';

/// Animated icon builder that counts the frames the plugin renders.
final class PerfIconCounter {
  PerfIconCounter._();

  /// Frames built since the last [reset].
  static int count = 0;

  /// Sets [count] back to zero.
  static void reset() => count = 0;

  /// Builds one icon frame and counts it.
  static Widget build(double value) {
    count++;
    return ColoredBox(
      color: Color.lerp(
        const Color(0xFF00897B),
        const Color(0xFF3F51B5),
        value,
      )!,
    );
  }
}
