import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';

/// Prefix-keyed handlers for system messages on the shared channel.
///
/// Messages for a prefix that has never had a handler are buffered (up to
/// [maxPending] per prefix) and replayed when one registers. Once a prefix
/// has been registered and removed, its messages are dropped so internal
/// traffic never reaches the raw data stream.
final class FloatyHandlerRegistry {
  /// Creates an empty registry.
  factory FloatyHandlerRegistry() = FloatyHandlerRegistry._;

  FloatyHandlerRegistry._();

  /// Maximum buffered messages per prefix.
  static const maxPending = 200;

  final Map<String, void Function(Map<String, dynamic>)> _handlers = {};
  final Map<String, List<Map<String, dynamic>>> _pending = {};
  final Set<String> _everRegistered = {};

  /// Registers [handler] for [prefix] and replays buffered messages.
  ///
  /// Throws a [StateError] when a different handler already owns
  /// [prefix], because only one instance per prefix receives messages.
  void register(
    String prefix,
    void Function(Map<String, dynamic> data) handler,
  ) {
    final previous = _handlers[prefix];
    if (previous != null && previous != handler) {
      throw StateError(
        'floaty_chatheads: "$prefix" already has a handler. Dispose the '
        'existing FloatyStateChannel, FloatyActionRouter, FloatyProxyHost, '
        'FloatyProxyClient or Kit before creating another one.',
      );
    }
    _handlers[prefix] = handler;
    _everRegistered.add(prefix);
    final buffered = _pending.remove(prefix);
    if (buffered != null && buffered.isNotEmpty) buffered.forEach(handler);
  }

  /// Removes the handler for [prefix], or only [handler] when given.
  void unregister(
    String prefix, [
    void Function(Map<String, dynamic> data)? handler,
  ]) {
    if (handler != null && _handlers[prefix] != handler) return;
    _handlers.remove(prefix);
  }

  /// Delivers or buffers [message] when it is a well formed system
  /// message. Returns `false` when it belongs on the raw stream.
  bool route(Map<dynamic, dynamic> message) {
    if (!message.containsKey(FloatyChannels.envelope)) return false;
    final prefix = message[FloatyChannels.envelope] as String?;
    final raw = prefix != null ? message[prefix] : null;
    if (prefix == null || raw is! Map) return false;
    final data = raw.cast<String, dynamic>();
    final handler = _handlers[prefix];
    if (handler != null) {
      handler(data);
      return true;
    }
    if (_everRegistered.contains(prefix)) return true;
    final queue = _pending.putIfAbsent(prefix, () => []);
    if (queue.length < maxPending) queue.add(data);
    return true;
  }

  /// Forgets every handler and buffered message.
  void clear() {
    _handlers.clear();
    _pending.clear();
    _everRegistered.clear();
  }
}
