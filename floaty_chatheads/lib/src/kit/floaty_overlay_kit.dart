import 'dart:async';

import 'package:floaty_chatheads/src/floaty_action_router.dart';
import 'package:floaty_chatheads/src/floaty_connection_state.dart';
import 'package:floaty_chatheads/src/floaty_proxy.dart';
import 'package:floaty_chatheads/src/floaty_state_channel.dart';
import 'package:floaty_chatheads/src/kit/floaty_kit_members.dart';
import 'package:floaty_chatheads/src/kit/kit_assembly.dart';

/// All-in-one communication bundle for the overlay side.
///
/// Bundles a queueing [FloatyActionRouter], [FloatyStateChannel],
/// [FloatyProxyClient] and [FloatyConnectionState] behind [dispose]:
///
/// ```dart
/// final kit = FloatyOverlayKit<MyState>(
///   stateToJson: (s) => s.toJson(),
///   stateFromJson: MyState.fromJson,
///   initialState: MyState(),
/// );
/// await kit.dispatch(IncrementAction(amount: 1));
/// final time = await kit.callService('time', 'now', fallback: () => '');
/// ```
///
/// A kit owns the router, state and proxy prefixes, so standalone ones
/// next to it throw. Untyped data goes through `FloatyOverlay.shareData`.
final class FloatyOverlayKit<S> with FloatyKitMembers<S> {
  /// Creates the overlay kit and its components.
  factory FloatyOverlayKit({
    required Map<String, dynamic> Function(S state) stateToJson,
    required S Function(Map<String, dynamic> json) stateFromJson,
    required S initialState,
    int maxQueueSize,
    QueueOverflowStrategy overflowStrategy,
    Duration proxyTimeout,
  }) = FloatyOverlayKit<S>._;

  FloatyOverlayKit._({
    required Map<String, dynamic> Function(S state) stateToJson,
    required S Function(Map<String, dynamic> json) stateFromJson,
    required S initialState,
    int maxQueueSize = 100,
    QueueOverflowStrategy overflowStrategy = QueueOverflowStrategy.dropOldest,
    Duration proxyTimeout = const Duration(seconds: 10),
  }) : this._parts(
         KitAssembly.build(
           () => FloatyActionRouter.overlay(
             maxQueueSize: maxQueueSize,
             overflowStrategy: overflowStrategy,
           ),
           () => FloatyStateChannel<S>.overlay(
             toJson: stateToJson,
             fromJson: stateFromJson,
             initialState: initialState,
           ),
           () => FloatyProxyClient(timeout: proxyTimeout),
           (router) => unawaited(router.dispose()),
           (state) => unawaited(state.dispose()),
         ),
       );

  FloatyOverlayKit._parts(
    (FloatyActionRouter, FloatyStateChannel<S>, FloatyProxyClient) parts,
  ) : router = parts.$1,
      stateChannel = parts.$2,
      proxyClient = parts.$3 {
    FloatyConnectionState.setUp();
  }

  @override
  final FloatyActionRouter router;

  @override
  final FloatyStateChannel<S> stateChannel;

  /// The underlying proxy client.
  final FloatyProxyClient proxyClient;

  /// Calls a service on the main app. While it is disconnected this returns
  /// [fallback]'s value, or throws [FloatyProxyDisconnectedException].
  Future<Object?> callService(
    String service,
    String method, {
    Map<String, dynamic> params = const {},
    Object? Function()? fallback,
  }) => proxyClient.call(service, method, params: params, fallback: fallback);

  /// Whether the main app is connected.
  bool get isConnected => FloatyConnectionState.isMainAppConnected;

  /// Fires on connect and disconnect.
  Stream<bool> get onConnectionChanged =>
      FloatyConnectionState.onConnectionChanged;

  /// Disposes the router, state channel and proxy client.
  Future<void> dispose() async {
    await Future.wait([router.dispose(), stateChannel.dispose()]);
    proxyClient.dispose();
  }
}
