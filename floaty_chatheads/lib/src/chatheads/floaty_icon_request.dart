import 'package:floaty_chatheads/src/icons/animated_icon_builder.dart';
import 'package:flutter/widgets.dart';

/// Widget icon options of one show call.
@immutable
final class FloatyIconRequest {
  /// Creates the request.
  const factory FloatyIconRequest({
    required Widget? iconWidget,
    required AnimatedIconBuilder? iconBuilder,
    required Widget? closeIconWidget,
    required Widget? closeBackgroundWidget,
    required bool animateIcon,
    required bool loop,
    required int fps,
    required double size,
    required double pixelRatio,
    required Duration duration,
  }) = FloatyIconRequest._;

  const FloatyIconRequest._({
    required this.iconWidget,
    required this.iconBuilder,
    required this.closeIconWidget,
    required this.closeBackgroundWidget,
    required this.animateIcon,
    required this.loop,
    required this.fps,
    required this.size,
    required this.pixelRatio,
    required this.duration,
  });

  /// Static bubble icon.
  final Widget? iconWidget;

  /// Animated bubble icon; wins over [iconWidget].
  final AnimatedIconBuilder? iconBuilder;

  /// Close target icon.
  final Widget? closeIconWidget;

  /// Close target background.
  final Widget? closeBackgroundWidget;

  /// Whether the animation starts once the chathead is shown.
  final bool animateIcon;

  /// Whether the animation is rendered once and looped natively.
  final bool loop;

  /// Animation frames per second.
  final int fps;

  /// Logical icon size.
  final double size;

  /// Rasterisation pixel ratio.
  final double pixelRatio;

  /// Length of one animation cycle.
  final Duration duration;

  /// Whether any widget needs rendering before the chathead is shown.
  bool get hasWidgets =>
      iconWidget != null ||
      iconBuilder != null ||
      closeIconWidget != null ||
      closeBackgroundWidget != null;
}
