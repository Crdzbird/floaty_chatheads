import 'dart:async';

import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:flutter/material.dart';

import 'notification_counter/counter_badge.dart';

part 'notification_counter/notification_counter_overlay_state.dart';

/// Badge overlay that displays a notification count.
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
