import 'package:material_ui/material_ui.dart';

import 'fullscreen_colors.dart';

/// Small round avatar shown beside received bubbles.
final class FullscreenBubbleAvatar extends StatelessWidget {
  /// Creates the small avatar.
  const factory({Key? key}) = FullscreenBubbleAvatar._;

  const new _({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 26,
      height: 26,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: fullscreenMessengerBlue,
      ),
      child: const Center(
        child: Text(
          'A',
          style: TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
