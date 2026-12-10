import 'dart:async';

import 'package:floaty_chatheads/src/icons/animated_icon_builder.dart';
import 'package:floaty_chatheads/src/icons/icon_animation_clock.dart';
import 'package:floaty_chatheads/src/icons/icon_frame_sender.dart';
import 'package:floaty_chatheads/src/icons/icon_loop_sender.dart';

/// Runs an animated icon either frame by frame from Dart or, with [loop],
/// as one pre-rendered cycle that native code repeats.
final class IconAnimationDriver {
  /// Creates a driver for chathead [id].
  factory IconAnimationDriver({
    required String id,
    required double size,
    required double pixelRatio,
    required bool loop,
  }) = IconAnimationDriver._;

  IconAnimationDriver._({
    required String id,
    required double size,
    required double pixelRatio,
    required this.loop,
  }) : _sender = IconFrameSender(id: id, size: size, pixelRatio: pixelRatio),
       _looper = IconLoopSender(id: id, size: size, pixelRatio: pixelRatio);

  /// Whether the animation is looped natively.
  final bool loop;

  final IconFrameSender _sender;
  final IconLoopSender _looper;
  final IconAnimationClock _clock = IconAnimationClock();
  bool _looping = false;

  /// Whether the animation is running.
  bool get isRunning => _clock.isRunning || _looping;

  /// Starts the animation with the builder returned by [builder].
  void start(AnimatedIconBuilder Function() builder, int fps, Duration cycle) {
    if (isRunning) return;
    _looping = loop;
    if (loop) return unawaited(_looper.start(builder(), fps, cycle));
    _clock.start(fps, () => unawaited(tick(builder(), cycle)));
  }

  /// Stops the animation, keeping the last frame.
  void stop() {
    _clock.stop();
    if (!_looping) return;
    _looping = false;
    unawaited(_looper.stop());
  }

  /// Renders and sends the frame for the current clock position.
  Future<void> tick(AnimatedIconBuilder builder, Duration cycle) =>
      _sender.send(() => builder(_clock.progress(cycle)));
}
