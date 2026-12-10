part of '../floaty_icon_options.dart';

/// The fields of [FloatyIconOptions].
@immutable
abstract base class _FloatyIconOptionsFields {
  const _FloatyIconOptionsFields({
    this.widget,
    this.builder,
    this.closeWidget,
    this.closeBackgroundWidget,
    this.animate = false,
    this.loop = false,
    this.fps = 24,
    this.size = 80,
    this.pixelRatio = 3,
    this.duration = const Duration(seconds: 1),
  });

  /// Static widget rendered as the bubble icon.
  final Widget? widget;

  /// Animated bubble icon, called with a value from 0.0 to 1.0; wins
  /// over [widget].
  final AnimatedIconBuilder? builder;

  /// Widget rendered as the close target icon.
  final Widget? closeWidget;

  /// Widget rendered as the close target background.
  final Widget? closeBackgroundWidget;

  /// Whether the [builder] animation starts once the chathead is shown.
  final bool animate;

  /// Whether one [builder] cycle is rendered once and looped natively.
  final bool loop;

  /// Animation frames per second.
  final int fps;

  /// Logical icon size the widgets are laid out at.
  final double size;

  /// Pixel ratio the widgets are rasterised at.
  final double pixelRatio;

  /// Length of one [builder] animation cycle.
  final Duration duration;
}
