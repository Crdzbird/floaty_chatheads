import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:floaty_chatheads/src/widget_to_icon_source.dart' as impl;
import 'package:flutter/widgets.dart';

/// The offscreen pipeline that turns widgets into chathead icon images,
/// for apps that drive `FloatyChatheads.updateChatHeadIcon` themselves.
///
/// Each call lays [Widget]s out in a `size` x `size` logical-pixel box
/// and rasterises them at `pixelRatio`, without touching the main widget
/// tree's frame budget. Most apps need only `widgetToIconSource` or
/// `FloatyIconOptions`.
final class FloatyWidgetRenderer {
  FloatyWidgetRenderer._();

  /// Test-only override for [ui.Image.toByteData].
  ///
  /// The Flutter test harness cannot extract bytes from rasterised images,
  /// so set this in `setUp` to return synthetic [ByteData] and exercise
  /// every render call; reset it to `null` in `tearDown`.
  @visibleForTesting
  static Future<ByteData> Function(ui.Image image, ui.ImageByteFormat format)?
  get testImageEncoder => impl.testImageEncoder;

  @visibleForTesting
  static set testImageEncoder(
    Future<ByteData> Function(ui.Image image, ui.ImageByteFormat format)?
    encoder,
  ) => impl.testImageEncoder = encoder;

  /// Renders [widget] into a [ui.Image].
  static Future<ui.Image> toImage(
    Widget widget, {
    required double size,
    double pixelRatio = 3.0,
  }) => impl.renderWidgetToImage(widget, size: size, pixelRatio: pixelRatio);

  /// Renders [widget] to PNG-encoded [ByteData].
  static Future<ByteData> toPngByteData(
    Widget widget, {
    required double size,
    double pixelRatio = 3.0,
  }) => impl.renderWidgetToPngByteData(
    widget,
    size: size,
    pixelRatio: pixelRatio,
  );

  /// Renders [widget] to raw RGBA bytes, ready for
  /// `FloatyChatheads.updateChatHeadIcon`.
  static Future<({ByteData bytes, int width, int height})> toRgbaByteData(
    Widget widget, {
    required double size,
    double pixelRatio = 3.0,
  }) => impl.renderWidgetToRgbaByteData(
    widget,
    size: size,
    pixelRatio: pixelRatio,
  );

  /// Renders [widget] to a PNG [Uint8List].
  static Future<Uint8List> toPngBytes(
    Widget widget, {
    required double size,
    double pixelRatio = 3.0,
  }) => impl.renderWidgetToBytes(widget, size: size, pixelRatio: pixelRatio);
}
