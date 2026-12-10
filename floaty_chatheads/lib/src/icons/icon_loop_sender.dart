import 'dart:math' as math;
import 'dart:typed_data';

import 'package:floaty_chatheads/src/icons/animated_icon_builder.dart';
import 'package:floaty_chatheads/src/widget_to_icon_source.dart';
import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';

/// Renders one animation cycle once and hands the frames to native code,
/// which loops them, so no frames cross the channel while it runs.
final class IconLoopSender {
  /// Creates a sender for chathead [id] rendering at [size] and
  /// [pixelRatio].
  factory IconLoopSender({
    required String id,
    required double size,
    required double pixelRatio,
  }) = IconLoopSender._;

  IconLoopSender._({
    required this.id,
    required this.size,
    required this.pixelRatio,
  });

  /// Target chathead ID.
  final String id;

  /// Logical icon size.
  final double size;

  /// Rasterisation pixel ratio.
  final double pixelRatio;

  int _generation = 0;

  /// Renders `fps * duration` frames of [builder] and starts the native
  /// loop, unless [stop] was called meanwhile.
  Future<void> start(
    AnimatedIconBuilder builder,
    int fps,
    Duration duration,
  ) async {
    final generation = ++_generation;
    final seconds = duration.inMicroseconds / Duration.microsecondsPerSecond;
    final count = math.max(1, (fps * seconds).round());
    final frames = <Uint8List>[];
    var width = 0;
    var height = 0;
    for (var i = 0; i < count; i++) {
      final rgba = await renderWidgetToRgbaByteData(
        builder(i / count),
        size: size,
        pixelRatio: pixelRatio,
      );
      final bytes = rgba.bytes;
      frames.add(
        bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
      );
      width = rgba.width;
      height = rgba.height;
    }
    if (generation != _generation) return;
    await FloatyChatheadsPlatform.instance.setChatHeadIconLoop(
      id,
      frames,
      width,
      height,
      Duration(microseconds: Duration.microsecondsPerSecond ~/ fps),
    );
  }

  /// Stops the native loop, keeping the frame on screen.
  Future<void> stop() {
    _generation++;
    return FloatyChatheadsPlatform.instance.setChatHeadIconLoop(
      id,
      const <Uint8List>[],
      0,
      0,
      Duration.zero,
    );
  }
}
