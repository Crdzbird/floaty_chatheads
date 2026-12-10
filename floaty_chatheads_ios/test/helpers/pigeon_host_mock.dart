import 'package:floaty_chatheads_ios/src/generated/floaty_chatheads_api.g.dart'
    as pigeon;
import 'package:floaty_chatheads_platform_interface/overlay_api.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Fakes the Swift side of the Pigeon host APIs and records every call.
final class PigeonHostMock {
  /// Creates a mock that answers each method with its entry in [replies].
  PigeonHostMock([this.replies = const <String, Object?>{}]);

  static const String _prefix = 'dev.flutter.pigeon.floaty_chatheads';

  static const List<String> _hostMethods = <String>[
    'checkPermission',
    'requestPermission',
    'showChatHead',
    'closeChatHead',
    'isChatHeadActive',
    'addChatHead',
    'removeChatHead',
    'updateBadge',
    'expandChatHead',
    'collapseChatHead',
    'prewarmEngine',
  ];

  static const List<String> _overlayMethods = <String>[
    'resizeContent',
    'updateFlag',
    'closeOverlay',
    'getOverlayPosition',
  ];

  /// Reply value per method name; methods not listed reply with `null`.
  final Map<String, Object?> replies;

  /// Every call received, as `MapEntry(methodName, arguments)`.
  final List<MapEntry<String, List<Object?>>> calls =
      <MapEntry<String, List<Object?>>>[];

  Iterable<MapEntry<String, String>> get _channels =>
      <MapEntry<String, String>>[
        for (final m in _hostMethods) MapEntry(m, '$_prefix.FloatyHostApi.$m'),
        for (final m in _overlayMethods)
          MapEntry(m, '$_prefix.FloatyOverlayHostApi.$m'),
      ];

  /// Names of the methods that were called, in order.
  List<String> get methods => calls.map((c) => c.key).toList();

  /// Installs a handler on every host API channel.
  void install() {
    for (final entry in _channels) {
      _set(entry.value, (message) async {
        calls.add(MapEntry(entry.key, (message as List<Object?>?) ?? []));
        return <Object?>[replies[entry.key]];
      });
    }
  }

  /// Removes every handler installed by [install].
  void uninstall() {
    for (final entry in _channels) {
      _set(entry.value, null);
    }
  }

  void _set(String name, Future<Object?> Function(Object?)? handler) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockDecodedMessageHandler<Object?>(
          BasicMessageChannel<Object?>(
            name,
            name.contains('.FloatyOverlayHostApi.')
                ? FloatyOverlayHostApi.pigeonChannelCodec
                : pigeon.FloatyHostApi.pigeonChannelCodec,
          ),
          handler,
        );
  }
}
