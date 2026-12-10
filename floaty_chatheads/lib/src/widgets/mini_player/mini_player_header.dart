part of '../floaty_mini_player.dart';

@Deprecated('Moves to a separate package in 4.0.0.')
final class _MiniPlayerHeader extends StatelessWidget {
  @Deprecated('Moves to a separate package in 4.0.0.')
  const _MiniPlayerHeader(this.player);

  final FloatyMiniPlayer player;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 4, top: 4),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (player.onClose != null)
          IconButton(
            icon: Icon(Icons.close, color: player._foreground.withAlpha(153)),
            iconSize: 18,
            onPressed: player.onClose,
            tooltip: 'Close player',
          ),
      ],
    ),
  );
}
