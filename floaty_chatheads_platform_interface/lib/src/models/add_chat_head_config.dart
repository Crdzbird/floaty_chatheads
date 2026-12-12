import 'package:floaty_chatheads_platform_interface/src/models/chat_head_semantics.dart';
import 'package:floaty_chatheads_platform_interface/src/models/icon_source.dart';
import 'package:flutter/foundation.dart' show immutable;

/// {@template add_chat_head_config}
/// Configuration for adding a chathead bubble to an existing group.
/// {@endtemplate}
@immutable
final class AddChatHeadConfig {
  /// {@macro add_chat_head_config}
  const factory AddChatHeadConfig({
    required String id,
    String? iconAsset,
    IconSource? iconSource,
    String? label,
  }) = AddChatHeadConfig._;

  const AddChatHeadConfig._({
    required this.id,
    this.iconAsset,
    this.iconSource,
    this.label,
  });

  /// {@template add_chat_head_config.id}
  /// Unique identifier for this bubble.
  /// {@endtemplate}
  final String id;

  /// {@template add_chat_head_config.icon_asset}
  /// Flutter asset path for the bubble's icon.
  ///
  /// Prefer using [iconSource] instead for multi-source support.
  /// {@endtemplate}
  final String? iconAsset;

  /// {@template add_chat_head_config.icon_source}
  /// Multi-source icon for the bubble.
  ///
  /// When provided, takes precedence over [iconAsset].
  /// {@endtemplate}
  final IconSource? iconSource;

  /// {@template add_chat_head_config.label}
  /// TalkBack label of this bubble, for example `Chat with Ana`.
  ///
  /// Falls back to [ChatHeadSemantics.label]. Android only, since iOS
  /// shows a single bubble.
  /// {@endtemplate}
  final String? label;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AddChatHeadConfig &&
          other.id == id &&
          other.iconAsset == iconAsset &&
          other.iconSource == iconSource &&
          other.label == label;

  @override
  int get hashCode => Object.hash(id, iconAsset, iconSource, label);
}
