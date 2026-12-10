import 'dart:math';

import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:material_ui/material_ui.dart';

import '../../utils.dart';

/// Shows a chathead whose icon is a sync glyph rotating at 24 fps.
///
/// The glyph depends only on the animation value, so `iconAnimationLoop`
/// renders one cycle once and native code repeats it: no frames cross the
/// channel while it spins. `keepEngineWarm` makes showing it again within
/// 30 seconds of closing instant.
///
/// Returns `false` when the overlay permission was not granted.
Future<bool> launchWidgetIconSpinningSync() async {
  if (!await ensureOverlayPermission()) return false;

  await Floaty.showWith(
    FloatyOptions(
      entryPoint: 'widgetIconOverlayMain',
      keepEngineWarm: const Duration(seconds: 30),
      contentWidth: 200,
      contentHeight: 160,
      notification: const NotificationConfig(title: 'Animated Icon Active'),
      icon: FloatyIconOptions(
        builder: (value) => Container(
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.teal,
          ),
          child: Center(
            child: Transform.rotate(
              angle: value * 2 * pi,
              child: const Icon(Icons.sync, color: Colors.white, size: 40),
            ),
          ),
        ),
        animate: true,
        loop: true,
        fps: 24,
        duration: const Duration(seconds: 2),
        closeWidget: const Icon(
          Icons.delete_forever,
          color: Colors.white,
          size: 28,
        ),
        closeBackgroundWidget: const DecoratedBox(
          decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.red),
          child: SizedBox.expand(),
        ),
      ),
    ),
  );
  return true;
}
