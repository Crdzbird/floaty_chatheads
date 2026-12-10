import 'package:floaty_chatheads_platform_interface/src/generated/floaty_overlay_api.g.dart';
import 'package:floaty_chatheads_platform_interface/src/models/overlay_position.dart';

/// Converts the Pigeon position reply into the public model.
extension OverlayPositionMessageMapper on OverlayPositionMessage {
  /// Returns the [OverlayPosition] described by this message.
  OverlayPosition toOverlayPosition() => OverlayPosition(x: x, y: y);
}
