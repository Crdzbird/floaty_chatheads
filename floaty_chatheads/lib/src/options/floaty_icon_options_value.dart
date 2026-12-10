part of '../floaty_icon_options.dart';

/// Copying and value equality of [FloatyIconOptions].
base mixin _FloatyIconOptionsValue on _FloatyIconOptionsFields {
  /// Returns a copy with the given fields replaced.
  FloatyIconOptions copyWith({
    Widget? widget,
    AnimatedIconBuilder? builder,
    Widget? closeWidget,
    Widget? closeBackgroundWidget,
    bool? animate,
    bool? loop,
    int? fps,
    double? size,
    double? pixelRatio,
    Duration? duration,
  }) => FloatyIconOptions(
    widget: widget ?? this.widget,
    builder: builder ?? this.builder,
    closeWidget: closeWidget ?? this.closeWidget,
    closeBackgroundWidget: closeBackgroundWidget ?? this.closeBackgroundWidget,
    animate: animate ?? this.animate,
    loop: loop ?? this.loop,
    fps: fps ?? this.fps,
    size: size ?? this.size,
    pixelRatio: pixelRatio ?? this.pixelRatio,
    duration: duration ?? this.duration,
  );

  List<Object?> get _props => [
    widget,
    builder,
    closeWidget,
    closeBackgroundWidget,
    animate,
    loop,
    fps,
    size,
    pixelRatio,
    duration,
  ];

  @override
  bool operator ==(Object other) =>
      other is FloatyIconOptions && listEquals(other._props, _props);

  @override
  int get hashCode => Object.hashAll(_props);
}
