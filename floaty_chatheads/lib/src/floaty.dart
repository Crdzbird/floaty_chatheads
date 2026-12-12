import 'dart:typed_data';

import 'package:floaty_chatheads/src/chatheads/add_chat_head_function.dart';
import 'package:floaty_chatheads/src/chatheads/floaty_add_chat_head.dart';
import 'package:floaty_chatheads/src/chatheads/floaty_closed_events.dart';
import 'package:floaty_chatheads/src/chatheads/floaty_icon_animation.dart';
import 'package:floaty_chatheads/src/floaty/floaty_show_command.dart';
import 'package:floaty_chatheads/src/floaty/floaty_toggle_command.dart';
import 'package:floaty_chatheads/src/floaty_channel.dart';
import 'package:floaty_chatheads/src/floaty_options.dart';
import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';

/// {@template floaty}
/// The one-stop API for showing and talking to a chathead: [showWith]
/// shows a [FloatyOptions] after the permission check, and [send] and
/// [onData] carry raw data to and from the overlay.
/// {@endtemplate}
abstract final class Floaty {
  static FloatyChatheadsPlatform get _platform =>
      FloatyChatheadsPlatform.instance;

  /// Whether the overlay permission is granted, asking for it if needed.
  static Future<bool> ensurePermission() =>
      FloatyShowCommand.ensurePermission();

  /// {@macro floaty_chatheads_platform.check_permission}
  static Future<bool> checkPermission() => _platform.checkPermission();

  /// {@macro floaty_chatheads_platform.request_permission}
  static Future<bool> requestPermission() => _platform.requestPermission();

  /// Ensures the overlay permission, then shows the chathead configured
  /// by [options]. Returns `false` if the user denied permission.
  static Future<bool> showWith([
    FloatyOptions options = const FloatyOptions(),
  ]) => FloatyShowCommand.showWith(options);

  /// Shows the chathead with [options] if it is closed; closes it if it
  /// is open. Returns `true` when it ends up visible.
  static Future<bool> toggleWith([
    FloatyOptions options = const FloatyOptions(),
  ]) => FloatyToggleCommand.toggleWith(options);

  /// {@macro floaty_chatheads_platform.prewarm}
  static Future<void> prewarm({
    String entryPoint = 'overlayMain',
    String? entryPointLibrary,
  }) => _platform.prewarm(entryPoint, entryPointLibrary: entryPointLibrary);

  /// Closes the chathead and stops its icon animation. No-op if closed.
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
  /// or `iconWidget`, rendered at `iconSize`, and an optional TalkBack
  /// `label` that falls back to `ChatHeadSemantics.label`.
  static const AddChatHeadFunction addChatHead = FloatyAddChatHead.add;

  /// {@macro floaty_chatheads_platform.remove_chat_head}
  static Future<void> removeChatHead(String id) => _platform.removeChatHead(id);

  /// {@macro floaty_chatheads_platform.update_chat_head_icon}
  static Future<void> updateIcon({
    required Uint8List rgbaBytes,
    required int width,
    required int height,
    String id = 'default',
  }) => _platform.updateChatHeadIcon(id, rgbaBytes, width, height);

  /// Whether the animated icon of `FloatyIconOptions.builder` is running.
  static bool get isIconAnimating => FloatyIconAnimation.isRunning;

  /// Starts the animated icon of the shown chathead, if it has one.
  static void startIconAnimation() => FloatyIconAnimation.start();

  /// Stops the animated icon, keeping its last frame.
  static void stopIconAnimation() => FloatyIconAnimation.stop();

  /// Sends [data] to the overlay, which receives it on
  /// `FloatyOverlay.onData`.
  static Future<void> send(Object? data) => FloatyChannel.send(data);

  /// Raw data sent by the overlay with `FloatyOverlay.shareData`.
  static Stream<Object?> get onData => FloatyChannel.rawMessages;

  /// Emits the chathead ID when the overlay closes natively or itself.
  static Stream<String> get onClosed => FloatyClosedEvents.stream;
}
