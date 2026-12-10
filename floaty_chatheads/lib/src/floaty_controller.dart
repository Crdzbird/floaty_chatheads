import 'dart:async';

import 'package:floaty_chatheads/src/floaty.dart';
import 'package:floaty_chatheads/src/floaty_options.dart';
import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';
import 'package:flutter/widgets.dart';

export 'package:floaty_chatheads/src/controller/floaty_controller_widget.dart';

part 'controller/floaty_controller_behavior.dart';
part 'controller/floaty_controller_legacy.dart';
part 'controller/floaty_controller_options.dart';

/// A [ChangeNotifier] that shows and closes the chathead for a widget's
/// lifecycle. Create it in `initState` (with `autoShow: true` to show
/// right away) and dispose it in `dispose`; rebuild with a
/// `ListenableBuilder` to follow [isActive].
final class FloatyController extends _FloatyControllerOptions
    with _FloatyControllerLegacy, _FloatyControllerBehavior {
  /// Creates a controller that shows [options]; [autoShow] shows the
  /// chathead immediately. The deprecated option parameters are ignored
  /// when [options] is given.
  factory FloatyController({
    FloatyOptions? options,
    bool autoShow,
    void Function(Object? data)? onData,
    void Function(Object error, StackTrace stack)? onError,
    @Deprecated('Use options: FloatyOptions(...). Removed in 4.0.0.')
    String entryPoint,
    @Deprecated('Use options: FloatyOptions(...). Removed in 4.0.0.')
    String? entryPointLibrary,
    @Deprecated('Use options: FloatyOptions(...). Removed in 4.0.0.')
    int? contentWidth,
    @Deprecated('Use options: FloatyOptions(...). Removed in 4.0.0.')
    int? contentHeight,
    @Deprecated('Use options: FloatyOptions(...). Removed in 4.0.0.')
    ContentSizePreset? sizePreset,
    @Deprecated('Use options: FloatyOptions(...). Removed in 4.0.0.')
    ChatHeadTheme? theme,
    @Deprecated('Use options: FloatyOptions(...). Removed in 4.0.0.')
    OverlayFlag flag,
    @Deprecated('Use options: FloatyOptions(...). Removed in 4.0.0.')
    bool enableDrag,
    @Deprecated('Use options: FloatyOptions(...). Removed in 4.0.0.')
    EntranceAnimation entranceAnimation,
    @Deprecated('Use options: FloatyOptions(...). Removed in 4.0.0.')
    PanelAnchor panelAnchor,
    @Deprecated('Use options: FloatyOptions(...). Removed in 4.0.0.')
    bool autoLaunchOnBackground,
    @Deprecated('Use options: FloatyOptions(...). Removed in 4.0.0.')
    bool persistOnAppClose,
    @Deprecated('Use options: FloatyOptions(...). Removed in 4.0.0.')
    bool debugMode,
    @Deprecated('Use options: FloatyOptions(...). Removed in 4.0.0.')
    ChatHeadAssets? assets,
    @Deprecated('Use options: FloatyOptions(...). Removed in 4.0.0.')
    NotificationConfig? notification,
    @Deprecated('Use options: FloatyOptions(...). Removed in 4.0.0.')
    SnapConfig? snap,
  }) = FloatyController._;

  FloatyController._({
    super.options,
    bool autoShow = false,
    super.onData,
    super.onError,
    super.entryPoint,
    super.entryPointLibrary,
    super.contentWidth,
    super.contentHeight,
    super.sizePreset,
    super.theme,
    super.flag,
    super.enableDrag,
    super.entranceAnimation,
    super.panelAnchor,
    super.autoLaunchOnBackground,
    super.persistOnAppClose,
    super.debugMode,
    super.assets,
    super.notification,
    super.snap,
  }) {
    if (autoShow) unawaited(show());
  }
}
