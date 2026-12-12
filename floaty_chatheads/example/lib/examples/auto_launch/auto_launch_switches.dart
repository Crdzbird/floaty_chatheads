import 'package:material_ui/material_ui.dart';

/// Card with the auto-launch, persist and stay-ready switches; a null
/// callback disables the matching switch.
final class AutoLaunchSwitches extends StatelessWidget {
  /// Creates the switch card.
  const factory({
    required bool autoLaunch,
    required bool persist,
    required bool stayReady,
    required ValueChanged<bool>? onAutoLaunchChanged,
    required ValueChanged<bool>? onPersistChanged,
    required ValueChanged<bool>? onStayReadyChanged,
    Key? key,
  }) = AutoLaunchSwitches._;

  const new _({
    required this.autoLaunch,
    required this.persist,
    required this.stayReady,
    required this.onAutoLaunchChanged,
    required this.onPersistChanged,
    required this.onStayReadyChanged,
    super.key,
  });

  /// Whether auto-launch on background is on.
  final bool autoLaunch;

  /// Whether persist on app close is on.
  final bool persist;

  /// Whether the service stays ready while the app is in the foreground.
  final bool stayReady;

  /// Called when the auto-launch switch changes.
  final ValueChanged<bool>? onAutoLaunchChanged;

  /// Called when the persist switch changes.
  final ValueChanged<bool>? onPersistChanged;

  /// Called when the stay-ready switch changes.
  final ValueChanged<bool>? onStayReadyChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SwitchListTile.adaptive(
              title: const Text('Auto-launch on background'),
              subtitle: const Text(
                'Show chathead when the app is backgrounded, '
                'dismiss when foregrounded.',
              ),
              value: autoLaunch,
              onChanged: onAutoLaunchChanged,
            ),
            const Divider(height: 1),
            SwitchListTile.adaptive(
              title: const Text('Persist on app close'),
              subtitle: const Text(
                'Keep the chathead alive even after the main '
                'app process is killed.',
              ),
              value: persist,
              onChanged: onPersistChanged,
            ),
            const Divider(height: 1),
            SwitchListTile.adaptive(
              title: const Text('Stay ready in the foreground'),
              subtitle: const Text(
                'Keep the service running while the app is open, so the '
                'chathead also shows after a swipe from Recents.',
              ),
              value: stayReady,
              onChanged: onStayReadyChanged,
            ),
          ],
        ),
      ),
    );
  }
}
