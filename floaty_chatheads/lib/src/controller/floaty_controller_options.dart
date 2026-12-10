part of '../floaty_controller.dart';

/// The configuration of [FloatyController].
abstract base class _FloatyControllerOptions extends ChangeNotifier {
  _FloatyControllerOptions({
    FloatyOptions? options,
    this.onData,
    this.onError,
    String entryPoint = 'overlayMain',
    String? entryPointLibrary,
    int? contentWidth,
    int? contentHeight,
    ContentSizePreset? sizePreset,
    ChatHeadTheme? theme,
    OverlayFlag flag = OverlayFlag.defaultFlag,
    bool enableDrag = true,
    EntranceAnimation entranceAnimation = EntranceAnimation.none,
    PanelAnchor panelAnchor = PanelAnchor.below,
    bool autoLaunchOnBackground = false,
    bool persistOnAppClose = false,
    bool debugMode = false,
    ChatHeadAssets? assets,
    NotificationConfig? notification,
    SnapConfig? snap,
  }) : options =
           options ??
           FloatyOptions(
             entryPoint: entryPoint,
             entryPointLibrary: entryPointLibrary,
             contentWidth: contentWidth,
             contentHeight: contentHeight,
             size: sizePreset ?? ContentSizePreset.card,
             theme: theme,
             flag: flag,
             enableDrag: enableDrag,
             entranceAnimation: entranceAnimation,
             panelAnchor: panelAnchor,
             autoLaunchOnBackground: autoLaunchOnBackground,
             persistOnAppClose: persistOnAppClose,
             debugMode: debugMode,
             assets: assets,
             notification: notification,
             snap: snap,
           );

  /// What [FloatyController.show] shows.
  final FloatyOptions options;

  /// Callback invoked when data arrives from the overlay.
  final void Function(Object? data)? onData;

  /// Callback invoked when an error occurs during show/close.
  final void Function(Object error, StackTrace stack)? onError;
}
