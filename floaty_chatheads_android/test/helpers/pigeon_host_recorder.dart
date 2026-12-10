import 'package:floaty_chatheads_android/src/generated/floaty_chatheads_api.g.dart'
    as pigeon;
import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';
import 'package:floaty_chatheads_platform_interface/overlay_api.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answers every Pigeon host channel and the overlay ping channel in tests,
/// recording the arguments each host method received.
final class PigeonHostRecorder {
  /// Creates a recorder that answers each method with `replies[method]`.
  ///
  /// When [overlayReady] is false the overlay ping is never answered.
  factory PigeonHostRecorder({
    Map<String, Object?> replies,
    bool overlayReady,
  }) = PigeonHostRecorder._;

  PigeonHostRecorder._({
    this.replies = const <String, Object?>{},
    this.overlayReady = true,
  });

  static const String _prefix = 'dev.flutter.pigeon.floaty_chatheads.';

  static const List<String> _hostMethods = <String>[
    'FloatyHostApi.checkPermission',
    'FloatyHostApi.requestPermission',
    'FloatyHostApi.showChatHead',
    'FloatyHostApi.closeChatHead',
    'FloatyHostApi.isChatHeadActive',
    'FloatyHostApi.addChatHead',
    'FloatyHostApi.removeChatHead',
    'FloatyHostApi.updateBadge',
    'FloatyHostApi.expandChatHead',
    'FloatyHostApi.collapseChatHead',
    'FloatyHostApi.updateChatHeadIcon',
    'FloatyHostApi.prewarmEngine',
    'FloatyHostApi.setChatHeadIconLoop',
    'FloatyOverlayHostApi.resizeContent',
    'FloatyOverlayHostApi.updateFlag',
    'FloatyOverlayHostApi.closeOverlay',
    'FloatyOverlayHostApi.getOverlayPosition',
  ];

  static const BasicMessageChannel<Object?> _overlay =
      BasicMessageChannel<Object?>(
        FloatyChannels.messenger,
        FloatyChannels.codec,
      );

  /// Reply returned by each host method, keyed by `Api.method`.
  final Map<String, Object?> replies;

  /// Whether the overlay answers the readiness ping.
  final bool overlayReady;

  /// Arguments received by each host method, keyed by `Api.method`.
  final Map<String, List<Object?>?> calls = <String, List<Object?>?>{};

  static TestDefaultBinaryMessenger get _messenger =>
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  static BasicMessageChannel<Object?> _channel(String method) =>
      BasicMessageChannel<Object?>(
        '$_prefix$method',
        method.startsWith('FloatyOverlayHostApi.')
            ? FloatyOverlayHostApi.pigeonChannelCodec
            : pigeon.FloatyHostApi.pigeonChannelCodec,
      );

  /// Installs the mock handlers.
  void install() {
    for (final method in _hostMethods) {
      _messenger.setMockDecodedMessageHandler<Object?>(_channel(method), (
        message,
      ) async {
        calls[method] = message as List<Object?>?;
        return <Object?>[replies[method]];
      });
    }
    _messenger.setMockDecodedMessageHandler<Object?>(
      _overlay,
      (_) async => overlayReady ? FloatyChannels.pong : null,
    );
  }

  /// Removes every handler installed by [install].
  void uninstall() {
    for (final method in _hostMethods) {
      _messenger.setMockDecodedMessageHandler<Object?>(_channel(method), null);
    }
    _messenger.setMockDecodedMessageHandler<Object?>(_overlay, null);
  }
}
