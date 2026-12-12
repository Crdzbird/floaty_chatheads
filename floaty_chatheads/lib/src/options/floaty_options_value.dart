part of '../floaty_options.dart';

/// Value equality of [FloatyOptions].
base mixin _FloatyOptionsValue on _FloatyOptionsFields {
  List<Object?> get _props => [
    entryPoint,
    entryPointLibrary,
    title,
    size,
    contentWidth,
    contentHeight,
    panelAnchor,
    entranceAnimation,
    flag,
    enableDrag,
    theme,
    semantics,
    snap,
    assets,
    notification,
    icon,
    autoLaunchOnBackground,
    persistOnAppClose,
    stayReadyInForeground,
    debugMode,
    readyTimeout,
    keepEngineWarm,
  ];

  @override
  bool operator ==(Object other) =>
      other is FloatyOptions && listEquals(other._props, _props);

  @override
  int get hashCode => Object.hashAll(_props);
}
