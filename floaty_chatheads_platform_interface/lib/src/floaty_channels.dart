import 'package:floaty_chatheads_platform_interface/src/floaty_message_codec.dart';
import 'package:flutter/services.dart';

/// Canonical channel names used by floaty_chatheads.
///
/// These names form the contract between the Dart side, the Android Kotlin
/// service (`utils/Constants.kt`), and the iOS Swift plugin
/// (`FloatyChatheadsPlugin.swift`). Any change here must be mirrored in both
/// native files or main app and overlay communication will silently break.
abstract final class FloatyChannels {
  /// Shared `BasicMessageChannel` used for main app and overlay messaging.
  ///
  /// Carries raw user payloads as well as system-routed messages for
  /// state sync, action routing, and proxy invocations.
  static const String messenger = 'ni.devotion.floaty_head/messenger';

  /// Codec of [messenger] on both sides. Native code forwards the encoded
  /// bytes untouched, so it must match on the main app and overlay.
  static const MessageCodec<Object?> codec = FloatyMessageCodec();

  /// Map key that marks a message on [messenger] as a system message.
  static const String envelope = '__floaty__';

  /// System prefix the main app sends to ask whether the overlay isolate
  /// is listening yet.
  static const String ping = '_floaty_ping';

  /// Reply the overlay isolate sends to [ping] once it is listening.
  static const String pong = '_floaty_pong';

  /// System prefix the overlay isolate sends once, as soon as it is
  /// listening, so `showChatHead` can return without polling.
  static const String ready = '_floaty_ready';
}
