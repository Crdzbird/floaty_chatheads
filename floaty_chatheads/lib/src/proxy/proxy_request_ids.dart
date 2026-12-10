import 'package:flutter/foundation.dart' show visibleForTesting;

/// Request ids shared by every `FloatyProxyClient` in the isolate, so a
/// reply can never complete another client's call.
final class ProxyRequestIds {
  ProxyRequestIds._();

  static int _next = 0;

  /// Returns the next unused id.
  static String next() => '${_next++}';

  /// Starts counting from zero again.
  @visibleForTesting
  static void reset() => _next = 0;
}
