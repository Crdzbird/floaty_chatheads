import 'package:floaty_chatheads/src/chatheads/floaty_icon_animation.dart';
import 'package:floaty_chatheads/src/chatheads/floaty_show_run.dart';
import 'package:floaty_chatheads/src/floaty_options.dart';
import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';

/// Implementation of `Floaty.showWith`, `Floaty.ensurePermission` and
/// `Floaty.close`.
abstract final class FloatyShowCommand {
  static FloatyChatheadsPlatform get _platform =>
      FloatyChatheadsPlatform.instance;

  /// Returns `true` when the overlay permission is granted, requesting it
  /// first if needed.
  static Future<bool> ensurePermission() async {
    if (await _platform.checkPermission()) return true;
    return await _platform.requestPermission();
  }

  /// Ensures the permission, then shows the chathead configured by
  /// [options]. Returns `false` when the permission was denied.
  static Future<bool> showWith([
    FloatyOptions options = const FloatyOptions(),
  ]) async {
    if (!await ensurePermission()) return false;
    await FloatyShowRun.run(
      assets: options.assets,
      icons: options.icon,
      config: (assets) => config(options, assets),
    );
    return true;
  }

  /// The [ChatHeadConfig] that [options] show with [assets] as icons.
  ///
  /// Explicit [FloatyOptions.contentWidth] or
  /// [FloatyOptions.contentHeight] drop the size preset, and
  /// [FloatyOptions.title] becomes the notification title unless
  /// [FloatyOptions.notification] is set.
  static ChatHeadConfig config(FloatyOptions options, ChatHeadAssets? assets) {
    final explicitSize =
        options.contentWidth != null || options.contentHeight != null;
    final title = options.title;
    return ChatHeadConfig(
      entryPoint: options.entryPoint,
      entryPointLibrary: options.entryPointLibrary,
      contentWidth: options.contentWidth,
      contentHeight: options.contentHeight,
      sizePreset: explicitSize ? null : options.size,
      flag: options.flag,
      enableDrag: options.enableDrag,
      entranceAnimation: options.entranceAnimation,
      panelAnchor: options.panelAnchor,
      theme: options.theme,
      semantics: options.semantics,
      debugMode: options.debugMode,
      autoLaunchOnBackground: options.autoLaunchOnBackground,
      persistOnAppClose: options.persistOnAppClose,
      stayReadyInForeground: options.stayReadyInForeground,
      assets: assets,
      notification:
          options.notification ??
          (title == null ? null : NotificationConfig(title: title)),
      snap: options.snap,
      readyTimeout: options.readyTimeout,
      keepEngineWarm: options.keepEngineWarm,
    );
  }

  /// Stops any icon animation and closes the chathead.
  static Future<void> close() {
    FloatyIconAnimation.dispose();
    return _platform.closeChatHead();
  }
}
