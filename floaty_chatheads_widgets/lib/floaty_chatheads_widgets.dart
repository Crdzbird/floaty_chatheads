/// Ready-made overlay widgets for `floaty_chatheads`.
///
/// Run one of them as the overlay of a chathead:
///
/// ```dart
/// @pragma('vm:entry-point')
/// void overlayMain() => FloatyOverlayApp.run(
///   const FloatyNotificationCard(title: 'New message', icon: Icons.message),
/// );
/// ```
///
/// - `FloatyMiniPlayer`: track info, progress and transport buttons.
/// - `FloatyNotificationCard`: a toast-style card with optional
///   `FloatyNotificationAction` buttons.
library;

export 'src/floaty_mini_player.dart';
export 'src/floaty_notification_action.dart';
export 'src/floaty_notification_card.dart';
