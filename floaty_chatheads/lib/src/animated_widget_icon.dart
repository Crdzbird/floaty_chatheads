import 'dart:async';

import 'package:floaty_chatheads/src/icons/animated_icon_builder.dart';
import 'package:floaty_chatheads/src/icons/icon_animation_driver.dart';
import 'package:floaty_chatheads/src/widget_to_icon_source.dart';
import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';
import 'package:flutter/widgets.dart';

export 'package:floaty_chatheads/src/icons/animated_icon_builder.dart';

/// Drives an animated chathead icon by periodically rendering a widget
/// offscreen and pushing the frames to the native layer. Call [init] and
/// pass [initialFrame] to `showChatHead`, then [start]; [dispose] when done.
final class AnimatedWidgetIcon {
  /// Creates the controller; [fps] and [duration] must be positive.
  factory AnimatedWidgetIcon({
    required String id,
    required AnimatedIconBuilder builder,
    int fps,
    double size,
    double pixelRatio,
    Duration duration,
    bool loop,
  }) = AnimatedWidgetIcon._;

  AnimatedWidgetIcon._({
    required this.id,
    required this.builder,
    this.fps = 24,
    this.size = 80,
    this.pixelRatio = 3.0,
    this.duration = const Duration(seconds: 1),
    this.loop = false,
  }) : assert(fps > 0, 'fps must be greater than zero'),
       assert(
         duration > Duration.zero,
         'duration must be greater than Duration.zero',
       );

  /// Chathead ID that this animation targets.
  final String id;

  /// Frames per second for the render loop.
  final int fps;

  /// Logical size (width = height) of the rendered icon.
  final double size;

  /// Device-pixel ratio for rasterisation.
  final double pixelRatio;

  /// One animation cycle; the builder value runs from 0.0 to 1.0 per cycle.
  final Duration duration;

  /// Whether [start] renders one cycle once and lets native code loop it
  /// instead of rendering every frame. Use when [builder] depends only on
  /// its progress value.
  final bool loop;

  /// The current builder. Assigning a new one takes effect next frame.
  AnimatedIconBuilder builder;

  IconSource? _initialFrame;
  late final IconAnimationDriver _driver = IconAnimationDriver(
    id: id,
    size: size,
    pixelRatio: pixelRatio,
    loop: loop,
  );

  /// The first rendered frame. Available after [init] completes.
  IconSource get initialFrame {
    assert(_initialFrame != null, 'Call init() before accessing initialFrame.');
    return _initialFrame!;
  }

  /// Whether the animation is currently running.
  bool get isRunning => _driver.isRunning;

  /// Renders the first frame and stores it as [initialFrame].
  Future<void> init() async => _initialFrame = await widgetToIconSource(
    builder(0),
    size: size,
    pixelRatio: pixelRatio,
  );

  /// Starts the animation at [fps], natively looped when [loop] is set.
  void start() => _driver.start(() => builder, fps, duration);

  /// Stops the animation; [start] can resume it.
  void stop() => _driver.stop();

  /// Stops the render loop and releases resources.
  void dispose() => stop();

  /// Renders a single frame and sends it to the platform. Called by the
  /// timer while running; exposed for testing only.
  @visibleForTesting
  Future<void> tick() => _driver.tick(builder, duration);
}
