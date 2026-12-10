import 'package:floaty_chatheads/src/icons/animated_icon_builder.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

part 'options/floaty_icon_options_fields.dart';
part 'options/floaty_icon_options_value.dart';

/// Widget icons of a chathead, passed as `FloatyOptions.icon`.
///
/// ```dart
/// Floaty.showWith(
///   FloatyOptions(
///     icon: FloatyIconOptions(
///       builder: (t) => Transform.rotate(angle: t * 6.28, child: logo),
///       animate: true,
///     ),
///   ),
/// );
/// ```
///
/// Icon priority: [builder], [widget], `FloatyOptions.assets`, then the
/// built-in defaults. Widgets are rendered to images at [size] logical
/// pixels and [pixelRatio], on platforms that draw native icons only;
/// elsewhere `FloatyOptions.assets` and the defaults apply.
@immutable
final class FloatyIconOptions extends _FloatyIconOptionsFields
    with _FloatyIconOptionsValue {
  /// Creates icon options; every field defaults to no widget icon.
  const factory FloatyIconOptions({
    Widget? widget,
    AnimatedIconBuilder? builder,
    Widget? closeWidget,
    Widget? closeBackgroundWidget,
    bool animate,
    bool loop,
    int fps,
    double size,
    double pixelRatio,
    Duration duration,
  }) = FloatyIconOptions._;

  const FloatyIconOptions._({
    super.widget,
    super.builder,
    super.closeWidget,
    super.closeBackgroundWidget,
    super.animate,
    super.loop,
    super.fps,
    super.size,
    super.pixelRatio,
    super.duration,
  });
}
