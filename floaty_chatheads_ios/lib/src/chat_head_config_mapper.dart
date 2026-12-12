import 'package:floaty_chatheads_ios/src/chat_head_semantics_mapper.dart';
import 'package:floaty_chatheads_ios/src/chat_head_theme_mapper.dart';
import 'package:floaty_chatheads_ios/src/generated/floaty_chatheads_api.g.dart'
    as pigeon;
import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';

/// Converts a platform-interface [ChatHeadConfig] to its Pigeon message.
extension ChatHeadConfigMapper on ChatHeadConfig {
  /// Returns the [pigeon.ChatHeadConfig] sent to the Swift host API.
  ///
  /// `assets` (icon overrides) and `notification.description` are
  /// intentionally not forwarded because the iOS overlay has no use for
  /// them.
  pigeon.ChatHeadConfig toPigeonConfig() {
    final size = ChatHeadConfigResolver.contentSize(this);
    final visibility = ChatHeadConfigResolver.notificationVisibility(
      notification,
    );
    final edge = ChatHeadConfigResolver.snapEdge(snap);
    return pigeon.ChatHeadConfig(
      entryPoint: entryPoint,
      entryPointLibrary: entryPointLibrary,
      contentWidth: size.width,
      contentHeight: size.height,
      notificationTitle: notification?.title,
      notificationIconAsset: notification?.iconAsset,
      flag: pigeon.OverlayFlagMessage.values.byName(flag.name),
      enableDrag: enableDrag,
      notificationVisibility: pigeon.NotificationVisibilityMessage.values
          .byName(visibility.name),
      snapEdge: pigeon.SnapEdgeMessage.values.byName(edge.name),
      snapMargin: ChatHeadConfigResolver.snapMargin(snap),
      persistPosition: ChatHeadConfigResolver.persistPosition(snap),
      entranceAnimation: pigeon.EntranceAnimationMessage.values.byName(
        entranceAnimation.name,
      ),
      panelAnchor: pigeon.PanelAnchorMessage.values.byName(panelAnchor.name),
      theme: theme?.toPigeonTheme(),
      debugMode: debugMode,
      autoLaunchOnBackground: autoLaunchOnBackground,
      persistOnAppClose: persistOnAppClose,
      keepEngineWarmMs: keepEngineWarm?.inMilliseconds,
      semantics: semantics?.toPigeonSemantics(),
    );
  }
}
