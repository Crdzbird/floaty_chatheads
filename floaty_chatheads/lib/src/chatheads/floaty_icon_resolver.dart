import 'package:floaty_chatheads/src/animated_widget_icon.dart';
import 'package:floaty_chatheads/src/chatheads/floaty_icon_animation.dart';
import 'package:floaty_chatheads/src/chatheads/floaty_icon_request.dart';
import 'package:floaty_chatheads/src/widget_to_icon_source.dart';
import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';
import 'package:flutter/widgets.dart';

/// Turns widget-based chathead icons into [ChatHeadAssets].
final class FloatyIconResolver {
  FloatyIconResolver._();

  /// Renders the widget icons of [request] in parallel and merges them
  /// over [assets]; widget sources win. Returns [assets] unchanged when no
  /// widget is given. An `iconBuilder` becomes the active
  /// [FloatyIconAnimation].
  static Future<ChatHeadAssets?> resolve(
    ChatHeadAssets? assets,
    FloatyIconRequest request,
  ) async {
    Future<IconSource?> render(Widget? widget) async => widget == null
        ? null
        : await widgetToIconSource(
            widget,
            size: request.size,
            pixelRatio: request.pixelRatio,
          );
    final builder = request.iconBuilder;
    final animated = builder == null
        ? null
        : AnimatedWidgetIcon(
            id: 'default',
            builder: builder,
            fps: request.fps,
            size: request.size,
            pixelRatio: request.pixelRatio,
            duration: request.duration,
            loop: request.loop,
          );
    final rendered = await Future.wait([
      if (animated != null) animated.init().then((_) => animated.initialFrame),
      if (animated == null) render(request.iconWidget),
      render(request.closeIconWidget),
      render(request.closeBackgroundWidget),
    ]);
    if (animated != null) FloatyIconAnimation.active = animated;
    final [icon, close, closeBg] = rendered;
    if (icon == null && close == null && closeBg == null) return assets;
    return ChatHeadAssets(
      icon:
          icon ??
          assets?.icon ??
          const IconSource.asset('assets/chatheadIcon.png'),
      closeIcon:
          close ??
          assets?.closeIcon ??
          const IconSource.asset('assets/close.png'),
      closeBackground:
          closeBg ??
          assets?.closeBackground ??
          const IconSource.asset('assets/closeBg.png'),
    );
  }
}
