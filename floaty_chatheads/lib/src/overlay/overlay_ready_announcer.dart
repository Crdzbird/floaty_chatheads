import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart'
    show FloatyChannels;
import 'package:flutter/services.dart';

/// Tells the main app that the overlay listens for messages.
///
/// The overlay engine can start before the native relay to the main app is
/// attached, and a message sent then is answered with `null` and lost. The
/// announcement is therefore repeated until the main app acknowledges it,
/// for at most [attempts] tries [interval] apart.
abstract final class OverlayReadyAnnouncer {
  static const BasicMessageChannel<Object?> _messenger =
      BasicMessageChannel<Object?>(
        FloatyChannels.messenger,
        FloatyChannels.codec,
      );

  /// Delay between two announcements.
  static const Duration interval = Duration(milliseconds: 16);

  /// Announcements sent before giving up; readiness pings take over then.
  static const int attempts = 200;

  static int _generation = 0;

  /// Stops repeating an announcement that is still running.
  static void stop() => _generation++;

  /// Sends the announcement until it is acknowledged. Returns whether it
  /// was. A newer announcement or [stop] ends the repetition.
  static Future<bool> announce() async {
    final generation = ++_generation;
    for (var i = 0; i < attempts && generation == _generation; i++) {
      final reply = await _messenger.send(<String, Object?>{
        FloatyChannels.envelope: FloatyChannels.ready,
        FloatyChannels.ready: <String, Object?>{},
      });
      if (reply == FloatyChannels.pong) return true;
      await Future<void>.delayed(interval);
    }
    return false;
  }
}
