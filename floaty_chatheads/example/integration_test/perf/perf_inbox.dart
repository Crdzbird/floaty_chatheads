import 'dart:async';

import 'package:floaty_chatheads/floaty_chatheads.dart';

/// Waits for the benchmark replies the perf overlay sends back.
final class PerfInbox {
  PerfInbox._();

  static final Map<String, Completer<void>> _waiters = {};
  static StreamSubscription<Object?>? _subscription;

  /// Starts listening to the overlay.
  static void start() {
    _subscription ??= Floaty.onData.listen(_onData);
  }

  /// Stops listening to the overlay.
  static Future<void> stop() async {
    await _subscription?.cancel();
    _subscription = null;
  }

  /// Runs [action] and returns the milliseconds until the overlay replies
  /// with [key], a `perf` kind optionally followed by `:id`.
  static Future<double> time(String key, Future<void> Function() action) {
    final reply = Completer<void>();
    _waiters[key] = reply;
    final stopwatch = Stopwatch()..start();
    return action()
        .then((_) => reply.future)
        .timeout(const Duration(seconds: 10))
        .then((_) => stopwatch.elapsedMicroseconds / 1000);
  }

  static void _onData(Object? message) {
    if (message is! Map) return;
    final id = message['id'];
    final key = id == null ? '${message['perf']}' : '${message['perf']}:$id';
    _waiters.remove(key)?.complete();
  }
}
