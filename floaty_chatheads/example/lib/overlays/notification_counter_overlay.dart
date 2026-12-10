import 'dart:async';

import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:floaty_chatheads_widgets/floaty_chatheads_widgets.dart';
import 'package:flutter/material.dart';

part 'notification_counter/notification_counter_overlay_state.dart';

/// Notification overlay built on `FloatyNotificationCard` from
/// `floaty_chatheads_widgets`.
///
/// Receives the count from the main app on [FloatyOverlay.onData] and can
/// send a 'clear' action back.
final class NotificationCounterOverlay extends StatefulWidget {
  /// Creates the notification counter overlay.
  const factory NotificationCounterOverlay({Key? key}) =
      NotificationCounterOverlay._;

  const NotificationCounterOverlay._({super.key});

  @override
  State<NotificationCounterOverlay> createState() =>
      _NotificationCounterOverlayState();
}
