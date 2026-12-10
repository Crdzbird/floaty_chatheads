import 'dart:typed_data';

import 'package:floaty_chatheads/src/chatheads/add_chat_head_function.dart';
import 'package:floaty_chatheads/src/chatheads/floaty_closed_events.dart';
import 'package:floaty_chatheads/src/chatheads/floaty_icon_animation.dart';
import 'package:floaty_chatheads/src/chatheads/floaty_show_chat_head.dart';
import 'package:floaty_chatheads/src/chatheads/show_chat_head_function.dart';
import 'package:floaty_chatheads/src/floaty.dart';
import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';

/// Permission checks, icon animation control and raw icon updates. Every
/// other call has moved to [Floaty], and the old members here are
/// deprecated. All members are static.
final class FloatyChatheads {
  FloatyChatheads._();

  static FloatyChatheadsPlatform get _platform =>
      FloatyChatheadsPlatform.instance;

  /// Whether an animated icon render loop is currently running.
  static bool get isIconAnimating => FloatyIconAnimation.isRunning;

  /// Stops the icon animation, keeping the last frame.
  static void stopIconAnimation() => FloatyIconAnimation.stop();

  /// Starts the icon animation configured via `FloatyIconOptions`, if any.
  static void startIconAnimation() => FloatyIconAnimation.start();

  /// Emits the chathead ID when the overlay closes natively or itself.
  @Deprecated('Use Floaty.onClosed. Removed in 4.0.0.')
  static Stream<String> get onClosed => FloatyClosedEvents.stream;

  /// Stream of messages sent from the overlay isolate.
  @Deprecated('Use Floaty.onData. Removed in 4.0.0.')
  static Stream<Object?> get onData => Floaty.onData;

  /// {@macro floaty_chatheads_platform.check_permission}
  static Future<bool> checkPermission() => _platform.checkPermission();

  /// {@macro floaty_chatheads_platform.request_permission}
  static Future<bool> requestPermission() => _platform.requestPermission();

  /// {@macro floaty_chatheads_platform.show_chat_head}
  @Deprecated('Use Floaty.showWith(FloatyOptions(...)). Removed in 4.0.0.')
  static const ShowChatHeadFunction showChatHead = FloatyShowChatHead.show;

  /// {@macro floaty_chatheads_platform.close_chat_head}
  @Deprecated('Use Floaty.close. Removed in 4.0.0.')
  static Future<void> closeChatHead() => Floaty.close();

  /// {@macro floaty_chatheads_platform.prewarm}
  @Deprecated('Use Floaty.prewarm. Removed in 4.0.0.')
  static const Future<void> Function({
    String entryPoint,
    String? entryPointLibrary,
  })
  prewarm = Floaty.prewarm;

  /// {@macro floaty_chatheads_platform.is_active}
  @Deprecated('Use Floaty.isActive. Removed in 4.0.0.')
  static Future<bool> isActive() => Floaty.isActive();

  /// {@macro floaty_chatheads_platform.add_chat_head}
  @Deprecated('Use Floaty.addChatHead. Removed in 4.0.0.')
  static const AddChatHeadFunction addChatHead = Floaty.addChatHead;

  /// {@macro floaty_chatheads_platform.remove_chat_head}
  @Deprecated('Use Floaty.removeChatHead. Removed in 4.0.0.')
  static Future<void> removeChatHead(String id) => Floaty.removeChatHead(id);

  /// {@macro floaty_chatheads_platform.update_badge}
  @Deprecated('Use Floaty.updateBadge. Removed in 4.0.0.')
  static Future<void> updateBadge(int count) => Floaty.updateBadge(count);

  /// {@macro floaty_chatheads_platform.expand_chat_head}
  @Deprecated('Use Floaty.expand. Removed in 4.0.0.')
  static Future<void> expandChatHead() => Floaty.expand();

  /// {@macro floaty_chatheads_platform.collapse_chat_head}
  @Deprecated('Use Floaty.collapse. Removed in 4.0.0.')
  static Future<void> collapseChatHead() => Floaty.collapse();

  /// {@macro floaty_chatheads_platform.update_chat_head_icon}
  static Future<void> updateChatHeadIcon({
    required Uint8List rgbaBytes,
    required int width,
    required int height,
    String id = 'default',
  }) => _platform.updateChatHeadIcon(id, rgbaBytes, width, height);

  /// Sends data from the main app to the overlay isolate.
  @Deprecated('Use Floaty.send. Removed in 4.0.0.')
  static Future<void> shareData(Object? data) => Floaty.send(data);

  /// Stops any icon animation and detaches the close handler.
  static void dispose() {
    FloatyIconAnimation.dispose();
    FloatyClosedEvents.reset();
  }
}
