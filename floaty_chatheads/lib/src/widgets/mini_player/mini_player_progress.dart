part of '../floaty_mini_player.dart';

@Deprecated('Moves to a separate package in 4.0.0.')
final class _MiniPlayerProgress extends StatelessWidget {
  @Deprecated('Moves to a separate package in 4.0.0.')
  const _MiniPlayerProgress(this.player);

  final FloatyMiniPlayer player;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(2),
      child: LinearProgressIndicator(
        value: player.progress.clamp(0, 1),
        backgroundColor: player._foreground.withAlpha(26),
        valueColor: AlwaysStoppedAnimation(player._accent),
        minHeight: 3,
      ),
    ),
  );
}
