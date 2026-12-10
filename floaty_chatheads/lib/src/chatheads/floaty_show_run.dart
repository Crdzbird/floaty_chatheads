import 'package:floaty_chatheads/src/chatheads/floaty_closed_events.dart';
import 'package:floaty_chatheads/src/chatheads/floaty_icon_animation.dart';
import 'package:floaty_chatheads/src/chatheads/floaty_icon_resolver.dart';
import 'package:floaty_chatheads/src/floaty_icon_options.dart';
import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';

/// Runs one show call: starts the overlay engine while widget icons
/// render, shows the chathead, then starts the icon animation. A show
/// requested while another is running shares that run.
final class FloatyShowRun {
  FloatyShowRun._();

  static Future<void>? _inFlight;

  /// Shows the chathead built by [config] once [icons] are rendered over
  /// [assets].
  static Future<void> run({
    required ChatHeadConfig Function(ChatHeadAssets? assets) config,
    required ChatHeadAssets? assets,
    required FloatyIconOptions icons,
  }) {
    final running = _inFlight;
    if (running != null) return running;
    final next = _inFlight = _run(config, assets, icons);
    return next.whenComplete(() => _inFlight = null);
  }

  static Future<void> _run(
    ChatHeadConfig Function(ChatHeadAssets? assets) config,
    ChatHeadAssets? assets,
    FloatyIconOptions icons,
  ) async {
    final platform = FloatyChatheadsPlatform.instance;
    FloatyIconAnimation.dispose();
    FloatyClosedEvents.attach();
    final renders = platform.supportsNativeIcons && _hasWidgets(icons);
    final warming = renders ? _prewarm(platform, config(assets)) : null;
    final resolved = renders
        ? await FloatyIconResolver.resolve(assets, icons)
        : assets;
    await warming;
    await platform.showChatHead(config(resolved));
    if (icons.animate) FloatyIconAnimation.start();
  }

  static bool _hasWidgets(FloatyIconOptions icons) =>
      icons.widget != null ||
      icons.builder != null ||
      icons.closeWidget != null ||
      icons.closeBackgroundWidget != null;

  static Future<void> _prewarm(
    FloatyChatheadsPlatform platform,
    ChatHeadConfig config,
  ) async {
    try {
      await platform.prewarm(
        config.entryPoint,
        entryPointLibrary: config.entryPointLibrary,
      );
    } on Object {
      return;
    }
  }
}
