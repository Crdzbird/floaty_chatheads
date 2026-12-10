import 'package:floaty_chatheads/src/generated/floaty_chatheads_overlay_api.g.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answers every `FloatyOverlayHostApi` channel with [reply] and records
/// each call with its decoded arguments.
final class OverlayHostRecorder {
  /// Creates a recorder that answers with `null` until [reply] is set.
  factory OverlayHostRecorder() = OverlayHostRecorder._;

  OverlayHostRecorder._();

  static const _methods = <String>[
    'resizeContent',
    'updateFlag',
    'closeOverlay',
    'getOverlayPosition',
    'updateBadgeFromOverlay',
    'getDebugInfo',
  ];

  static const MessageCodec<Object?> _codec =
      FloatyOverlayHostApi.pigeonChannelCodec;

  /// The value returned to every call.
  Object? reply;

  /// Calls received, each as `[method, arguments]`.
  final List<List<Object?>> calls = [];

  static TestDefaultBinaryMessenger get _messenger =>
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  static String _channel(String method) =>
      'dev.flutter.pigeon.floaty_chatheads.FloatyOverlayHostApi.$method';

  /// Installs the mock handlers.
  void attach() {
    for (final method in _methods) {
      _messenger.setMockMessageHandler(_channel(method), (message) async {
        calls.add([method, _codec.decodeMessage(message)]);
        return _codec.encodeMessage(<Object?>[reply]);
      });
    }
  }

  /// Removes the mock handlers.
  void detach() {
    for (final method in _methods) {
      _messenger.setMockMessageHandler(_channel(method), null);
    }
  }
}
