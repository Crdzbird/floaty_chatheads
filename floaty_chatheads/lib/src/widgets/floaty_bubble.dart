import 'package:flutter/material.dart';

/// A round bubble showing the first letter of [label], or a chat icon
/// when [label] is null or empty.
///
/// On iOS the collapsed chathead is the overlay's own Flutter view at
/// bubble size. Pass a [FloatyBubble] as `bubble:` to
/// `FloatyOverlayApp.run` so a panel built for a larger window is not
/// squeezed into the bubble:
///
/// ```dart
/// FloatyOverlayApp.run(
///   const ChatPanel(),
///   bubble: const FloatyBubble(label: 'Chat'),
/// );
/// ```
final class FloatyBubble extends StatelessWidget {
  /// Creates a bubble for [label].
  const factory FloatyBubble({Key? key, String? label, Color? color}) =
      FloatyBubble._;

  const FloatyBubble._({super.key, this.label, this.color});

  /// Text whose first letter is drawn in the bubble.
  final String? label;

  /// Bubble color. Defaults to the theme's primary color.
  final Color? color;

  /// Below this width or height an overlay counts as the collapsed bubble.
  static const double compactSize = 120;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final background = color ?? theme.colorScheme.primary;
    final foreground =
        ThemeData.estimateBrightnessForColor(background) == Brightness.dark
        ? Colors.white
        : Colors.black;
    final text = label;
    return Material(
      color: background,
      shape: const CircleBorder(),
      child: Center(
        child: text == null || text.isEmpty
            ? Icon(Icons.chat_bubble, color: foreground)
            : Text(
                text.characters.first.toUpperCase(),
                style: theme.textTheme.titleLarge?.copyWith(color: foreground),
              ),
      ),
    );
  }
}
