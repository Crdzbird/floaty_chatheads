part of 'floaty_chatheads_platform.dart';

/// Engine warm-up and looping icon controls of [FloatyChatheadsPlatform].
mixin _FloatyChatheadsEngine {
  /// {@template floaty_chatheads_platform.prewarm}
  /// Starts the overlay engine for [entryPoint] before the chathead is
  /// shown, so the next `showChatHead` with the same entry point skips
  /// engine startup. Does nothing when that engine is already running.
  /// {@endtemplate}
  Future<void> prewarm(String entryPoint, {String? entryPointLibrary}) =>
      FloatyChatheadsPlatform._unimplemented('prewarm');

  /// {@template floaty_chatheads_platform.set_chat_head_icon_loop}
  /// Replaces the icon of chathead [id] with a looping animation.
  ///
  /// [frames] are raw RGBA images of [width] x [height] pixels. Native code
  /// shows one every [frameInterval] until the icon changes or the
  /// chathead closes, so no frames cross the channel while it loops. Only
  /// used where [FloatyChatheadsPlatform.supportsNativeIcons] is true.
  /// {@endtemplate}
  Future<void> setChatHeadIconLoop(
    String id,
    List<Uint8List> frames,
    int width,
    int height,
    Duration frameInterval,
  ) => FloatyChatheadsPlatform._unimplemented('setChatHeadIconLoop');
}
