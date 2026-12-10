import 'dart:typed_data';

import 'package:floaty_chatheads_android/src/generated/floaty_chatheads_api.g.dart'
    as pigeon;
import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';

/// Native icon calls of the Android implementation. Pigeon runs both on a
/// background task queue, so bitmaps are built off the main thread.
mixin AndroidIconCalls on FloatyChatheadsPlatform {
  final pigeon.FloatyHostApi _iconApi = pigeon.FloatyHostApi();

  @override
  Future<void> updateChatHeadIcon(
    String id,
    Uint8List rgbaBytes,
    int width,
    int height,
  ) => _iconApi.updateChatHeadIcon(id, rgbaBytes, width, height);

  @override
  Future<void> setChatHeadIconLoop(
    String id,
    List<Uint8List> frames,
    int width,
    int height,
    Duration frameInterval,
  ) => _iconApi.setChatHeadIconLoop(
    id,
    frames,
    width,
    height,
    frameInterval.inMilliseconds,
  );
}
