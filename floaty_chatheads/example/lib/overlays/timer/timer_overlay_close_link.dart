import 'dart:async';

import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:material_ui/material_ui.dart';

/// Small grey "Close" text that closes the stopwatch overlay.
final class TimerOverlayCloseLink extends StatelessWidget {
  /// Creates the close link.
  const factory({Key? key}) = TimerOverlayCloseLink._;

  const new _({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => unawaited(FloatyOverlay.closeOverlay()),
      child: Text(
        'Close',
        style: TextStyle(color: Colors.grey.shade500, fontSize: 10),
      ),
    );
  }
}
