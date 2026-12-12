part of '../floaty_options.dart';

/// [FloatyOptions.copyWith].
base mixin _FloatyOptionsCopy on _FloatyOptionsFields {
  /// Returns a copy with the given fields replaced.
  FloatyOptions copyWith({
    String? entryPoint,
    String? entryPointLibrary,
    String? title,
    ContentSizePreset? size,
    int? contentWidth,
    int? contentHeight,
    PanelAnchor? panelAnchor,
    EntranceAnimation? entranceAnimation,
    OverlayFlag? flag,
    bool? enableDrag,
    ChatHeadTheme? theme,
    ChatHeadSemantics? semantics,
    SnapConfig? snap,
    ChatHeadAssets? assets,
    NotificationConfig? notification,
    FloatyIconOptions? icon,
    bool? autoLaunchOnBackground,
    bool? persistOnAppClose,
    bool? stayReadyInForeground,
    bool? debugMode,
    Duration? readyTimeout,
    Duration? keepEngineWarm,
  }) => FloatyOptions(
    entryPoint: entryPoint ?? this.entryPoint,
    entryPointLibrary: entryPointLibrary ?? this.entryPointLibrary,
    title: title ?? this.title,
    size: size ?? this.size,
    contentWidth: contentWidth ?? this.contentWidth,
    contentHeight: contentHeight ?? this.contentHeight,
    panelAnchor: panelAnchor ?? this.panelAnchor,
    entranceAnimation: entranceAnimation ?? this.entranceAnimation,
    flag: flag ?? this.flag,
    enableDrag: enableDrag ?? this.enableDrag,
    theme: theme ?? this.theme,
    semantics: semantics ?? this.semantics,
    snap: snap ?? this.snap,
    assets: assets ?? this.assets,
    notification: notification ?? this.notification,
    icon: icon ?? this.icon,
    autoLaunchOnBackground:
        autoLaunchOnBackground ?? this.autoLaunchOnBackground,
    persistOnAppClose: persistOnAppClose ?? this.persistOnAppClose,
    stayReadyInForeground: stayReadyInForeground ?? this.stayReadyInForeground,
    debugMode: debugMode ?? this.debugMode,
    readyTimeout: readyTimeout ?? this.readyTimeout,
    keepEngineWarm: keepEngineWarm ?? this.keepEngineWarm,
  );
}
