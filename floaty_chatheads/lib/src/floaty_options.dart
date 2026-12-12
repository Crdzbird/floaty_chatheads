import 'package:floaty_chatheads/src/floaty_icon_options.dart';
import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';
import 'package:flutter/foundation.dart';

part 'options/floaty_options_copy.dart';
part 'options/floaty_options_fields.dart';
part 'options/floaty_options_value.dart';

/// Everything `Floaty.showWith` can configure, as one `const` value:
///
/// ```dart
/// const chat = FloatyOptions(
///   title: 'Chat',
///   size: ContentSizePreset.halfScreen,
///   snap: SnapConfig(edge: SnapEdge.left),
/// );
/// await Floaty.showWith(chat);
/// await Floaty.showWith(chat.copyWith(debugMode: true));
/// ```
///
/// The defaults match a bare `Floaty.showWith()` call. Nullable fields
/// cannot be cleared through [copyWith]; build a new value instead.
@immutable
final class FloatyOptions extends _FloatyOptionsFields
    with _FloatyOptionsCopy, _FloatyOptionsValue {
  /// Creates show options; every field has the documented default.
  const factory({
    String entryPoint,
    String? entryPointLibrary,
    String? title,
    ContentSizePreset? size,
    int? contentWidth,
    int? contentHeight,
    PanelAnchor panelAnchor,
    EntranceAnimation entranceAnimation,
    OverlayFlag flag,
    bool enableDrag,
    ChatHeadTheme? theme,
    ChatHeadSemantics? semantics,
    SnapConfig? snap,
    ChatHeadAssets? assets,
    NotificationConfig? notification,
    FloatyIconOptions icon,
    bool autoLaunchOnBackground,
    bool persistOnAppClose,
    bool stayReadyInForeground,
    bool debugMode,
    Duration readyTimeout,
    Duration? keepEngineWarm,
  }) = FloatyOptions._;

  const new _({
    super.entryPoint,
    super.entryPointLibrary,
    super.title,
    super.size,
    super.contentWidth,
    super.contentHeight,
    super.panelAnchor,
    super.entranceAnimation,
    super.flag,
    super.enableDrag,
    super.theme,
    super.semantics,
    super.snap,
    super.assets,
    super.notification,
    super.icon,
    super.autoLaunchOnBackground,
    super.persistOnAppClose,
    super.stayReadyInForeground,
    super.debugMode,
    super.readyTimeout,
    super.keepEngineWarm,
  });
}
