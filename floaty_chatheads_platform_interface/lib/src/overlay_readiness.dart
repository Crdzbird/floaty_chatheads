import 'dart:async';

import 'package:floaty_chatheads_platform_interface/src/floaty_channels.dart';
import 'package:floaty_chatheads_platform_interface/src/models/chat_head_config.dart';
import 'package:floaty_chatheads_platform_interface/src/overlay_not_ready_exception.dart';
import 'package:flutter/services.dart';

/// Confirms the overlay isolate is listening before `showChatHead`
/// returns, so data sent right after showing is not lost and a broken
/// entry point fails loudly instead of leaving a blank overlay.
///
/// A new overlay announces itself with [FloatyChannels.ready]; a reused one
/// answers the first ping at once. Slower pings run only as a fallback.
final class OverlayReadiness {
  const OverlayReadiness._();

  static const BasicMessageChannel<Object?> _channel =
      BasicMessageChannel<Object?>(
        FloatyChannels.messenger,
        FloatyChannels.codec,
      );

  static const Map<String, Object?> _ping = <String, Object?>{
    FloatyChannels.envelope: FloatyChannels.ping,
    FloatyChannels.ping: <String, Object?>{},
  };

  static const Duration _pingTimeout = Duration(milliseconds: 300);
  static const Duration _retryDelay = Duration(milliseconds: 16);

  static Completer<bool>? _announced;

  /// Records that the overlay announced itself. Called by the main app's
  /// message handler when [FloatyChannels.ready] arrives.
  static void markReady() {
    final announced = _announced;
    if (announced == null || announced.isCompleted) return;
    announced.complete(true);
  }

  /// Runs [show], then waits up to `config.readyTimeout` for the overlay.
  /// On timeout runs [closeOverlay] and throws
  /// [FloatyOverlayNotReadyException]. `Duration.zero` skips the check.
  static Future<void> show(
    ChatHeadConfig config, {
    required Future<void> Function() show,
    required Future<void> Function() closeOverlay,
  }) async {
    _announced = Completer<bool>();
    await show();
    await ensureReady(config, closeOverlay: closeOverlay);
  }

  /// Waits up to `config.readyTimeout` for the overlay to answer. On
  /// timeout runs [closeOverlay] and throws
  /// [FloatyOverlayNotReadyException]. `Duration.zero` skips the check.
  static Future<void> ensureReady(
    ChatHeadConfig config, {
    required Future<void> Function() closeOverlay,
  }) async {
    if (config.readyTimeout == Duration.zero) return;
    if (await waitUntilReady(config.readyTimeout)) return;
    await closeOverlay();
    throw FloatyOverlayNotReadyException(
      entryPoint: config.entryPoint,
      entryPointLibrary: config.entryPointLibrary,
      timeout: config.readyTimeout,
    );
  }

  /// Waits until the overlay announces itself or answers a ping, or
  /// [timeout] elapses. Returns whether it is listening.
  static Future<bool> waitUntilReady(Duration timeout) async {
    final done = _announced ??= Completer<bool>();
    final watch = Stopwatch()..start();
    while (!done.isCompleted && watch.elapsed < timeout) {
      final pong = await Future.any([_pingOnce(), done.future]);
      if (pong && !done.isCompleted) done.complete(true);
      await Future.any([Future<void>.delayed(_retryDelay), done.future]);
    }
    _announced = null;
    return done.isCompleted && await done.future;
  }

  static Future<bool> _pingOnce() async {
    final reply = await _channel
        .send(_ping)
        .timeout(_pingTimeout, onTimeout: () => null);
    return reply == FloatyChannels.pong;
  }
}
