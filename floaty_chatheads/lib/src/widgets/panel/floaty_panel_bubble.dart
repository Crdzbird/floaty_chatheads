part of '../floaty_simple_panel.dart';

final class _PanelBubble extends StatelessWidget {
  const _PanelBubble({required this.title, required this.color});

  final String? title;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final background = color ?? theme.colorScheme.primary;
    final foreground =
        ThemeData.estimateBrightnessForColor(background) == Brightness.dark
        ? Colors.white
        : Colors.black;
    final text = title;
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
