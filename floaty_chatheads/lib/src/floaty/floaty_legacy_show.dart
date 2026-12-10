import 'package:floaty_chatheads/src/floaty/floaty_show_command.dart';
import 'package:floaty_chatheads/src/floaty_icon_options.dart';
import 'package:floaty_chatheads/src/floaty_options.dart';
import 'package:floaty_chatheads/src/icons/animated_icon_builder.dart';
import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';
import 'package:flutter/widgets.dart';

/// Implementation of the deprecated named-parameter `Floaty.show`.
final class FloatyLegacyShow {
  FloatyLegacyShow._();

  /// Packs the named parameters into a [FloatyOptions] and calls
  /// [FloatyShowCommand.showWith].
  static Future<bool> show({
    String entryPoint = 'overlayMain',
    String? entryPointLibrary,
    String? title,
    ContentSizePreset? size = ContentSizePreset.card,
    int? contentWidth,
    int? contentHeight,
    PanelAnchor panelAnchor = PanelAnchor.below,
    EntranceAnimation entranceAnimation = EntranceAnimation.none,
    OverlayFlag flag = OverlayFlag.defaultFlag,
    bool enableDrag = true,
    ChatHeadTheme? theme,
    SnapConfig? snap,
    ChatHeadAssets? assets,
    NotificationConfig? notification,
    bool autoLaunchOnBackground = false,
    bool persistOnAppClose = false,
    bool debugMode = false,
    Widget? iconWidget,
    AnimatedIconBuilder? iconBuilder,
    Widget? closeIconWidget,
    Widget? closeBackgroundWidget,
    bool animateIcon = false,
    int iconAnimationFps = 24,
    double iconSize = 80,
    double iconPixelRatio = 3,
    Duration iconAnimationDuration = const Duration(seconds: 1),
    Duration readyTimeout = const Duration(seconds: 10),
    bool iconAnimationLoop = false,
    Duration? keepEngineWarm,
  }) => FloatyShowCommand.showWith(
    FloatyOptions(
      entryPoint: entryPoint,
      entryPointLibrary: entryPointLibrary,
      title: title,
      size: size,
      contentWidth: contentWidth,
      contentHeight: contentHeight,
      panelAnchor: panelAnchor,
      entranceAnimation: entranceAnimation,
      flag: flag,
      enableDrag: enableDrag,
      theme: theme,
      snap: snap,
      assets: assets,
      notification: notification,
      autoLaunchOnBackground: autoLaunchOnBackground,
      persistOnAppClose: persistOnAppClose,
      debugMode: debugMode,
      icon: FloatyIconOptions(
        widget: iconWidget,
        builder: iconBuilder,
        closeWidget: closeIconWidget,
        closeBackgroundWidget: closeBackgroundWidget,
        animate: animateIcon,
        loop: iconAnimationLoop,
        fps: iconAnimationFps,
        size: iconSize,
        pixelRatio: iconPixelRatio,
        duration: iconAnimationDuration,
      ),
      readyTimeout: readyTimeout,
      keepEngineWarm: keepEngineWarm,
    ),
  );
}
