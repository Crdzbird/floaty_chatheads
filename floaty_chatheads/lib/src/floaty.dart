import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:floaty_chatheads/src/chatheads/add_chat_head_function.dart';
import 'package:floaty_chatheads/src/chatheads/floaty_add_chat_head.dart';
import 'package:floaty_chatheads/src/chatheads/floaty_closed_events.dart';
import 'package:floaty_chatheads/src/floaty/floaty_legacy_show.dart';
import 'package:floaty_chatheads/src/floaty/floaty_show_command.dart';
import 'package:floaty_chatheads/src/floaty/floaty_show_function.dart';
import 'package:floaty_chatheads/src/floaty/floaty_toggle_command.dart';
import 'package:floaty_chatheads/src/floaty_channel.dart';
import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';

/// {@template floaty}
/// The one-stop API for showing and talking to a chathead. It handles the
/// overlay permission, then shows the chathead with a [FloatyOptions]:
///
/// ```dart
/// @pragma('vm:entry-point')
/// void overlayMain() => FloatyOverlayApp.run(
///   const FloatySimplePanel(title: 'Hello', child: Text('Hi there.')),
/// );
///
/// ElevatedButton(onPressed: Floaty.showWith, child: const Text('Show'));
/// ```
///
/// Messaging has one path: [send] and [onData] carry raw data (the
/// overlay side uses `FloatyOverlay.shareData` and `FloatyOverlay.onData`),
/// [FloatyHostKit] and [FloatyOverlayKit] add typed actions, state and
/// RPC on top, and [FloatyProxyStream] carries high-frequency streams.
/// {@endtemplate}
final class Floaty {
  Floaty._();

  static FloatyChatheadsPlatform get _platform =>
      FloatyChatheadsPlatform.instance;

  /// Returns `true` when the overlay permission is granted, requesting
  /// it from the user first if needed. Always `true` on iOS.
  static Future<bool> ensurePermission() =>
      FloatyShowCommand.ensurePermission();

  /// Checks the overlay permission (Android), requests it if needed, then
  /// shows the chathead configured by [options]. Returns `false` if the
  /// user denied permission.
  static Future<bool> showWith([
    FloatyOptions options = const FloatyOptions(),
  ]) => FloatyShowCommand.showWith(options);

  /// Shows the chathead with [options] if it is closed; closes it if it
  /// is open. Returns `true` when it ends up visible.
  static Future<bool> toggleWith([
    FloatyOptions options = const FloatyOptions(),
  ]) => FloatyToggleCommand.toggleWith(options);

  /// Named-parameter form of [showWith].
  @Deprecated('Use Floaty.showWith(FloatyOptions(...)). Removed in 4.0.0.')
  static const FloatyShowFunction show = FloatyLegacyShow.show;

  /// Named-parameter form of [toggleWith].
  @Deprecated('Use Floaty.toggleWith(FloatyOptions(...)). Removed in 4.0.0.')
  static const FloatyShowFunction toggle = FloatyToggleCommand.toggle;

  /// {@macro floaty_chatheads_platform.prewarm}
  static Future<void> prewarm({
    String entryPoint = 'overlayMain',
    String? entryPointLibrary,
  }) => _platform.prewarm(entryPoint, entryPointLibrary: entryPointLibrary);

  /// Closes the chathead. No-op if already closed.
  static Future<void> close() => FloatyShowCommand.close();

  /// Whether the chathead is currently visible.
  static Future<bool> isActive() => _platform.isActive();

  /// {@macro floaty_chatheads_platform.expand_chat_head}
  static Future<void> expand() => _platform.expandChatHead();

  /// {@macro floaty_chatheads_platform.collapse_chat_head}
  static Future<void> collapse() => _platform.collapseChatHead();

  /// {@macro floaty_chatheads_platform.update_badge}
  static Future<void> updateBadge(int count) => _platform.updateBadge(count);

  /// {@macro floaty_chatheads_platform.add_chat_head} Takes `iconSource`
  /// or `iconWidget`, rendered at `iconSize`.
  static const AddChatHeadFunction addChatHead = FloatyAddChatHead.add;

  /// {@macro floaty_chatheads_platform.remove_chat_head}
  static Future<void> removeChatHead(String id) => _platform.removeChatHead(id);

  /// Sends [data] to the overlay, which receives it on
  /// `FloatyOverlay.onData`. The one raw send path of the main app.
  static Future<void> send(Object? data) => FloatyChannel.send(data);

  /// Raw data sent by the overlay with `FloatyOverlay.shareData`.
  static Stream<Object?> get onData => FloatyChannel.rawMessages;

  /// Emits the chathead ID when the overlay closes natively or itself.
  static Stream<String> get onClosed => FloatyClosedEvents.stream;
}
