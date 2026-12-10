import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:floaty_chatheads/src/icons/floaty_widget_renderer.dart';
import 'package:floaty_chatheads/src/widget_to_icon_source.dart' as impl;
import 'package:flutter/widgets.dart';

/// Test-only override for [ui.Image.toByteData].
@Deprecated(
  'Use FloatyWidgetRenderer.testImageEncoder from '
  'package:floaty_chatheads/testing.dart. Removed in 4.0.0.',
)
@visibleForTesting
Future<ByteData> Function(ui.Image image, ui.ImageByteFormat format)?
get testImageEncoder => impl.testImageEncoder;

@Deprecated(
  'Use FloatyWidgetRenderer.testImageEncoder from '
  'package:floaty_chatheads/testing.dart. Removed in 4.0.0.',
)
@visibleForTesting
set testImageEncoder(
  Future<ByteData> Function(ui.Image image, ui.ImageByteFormat format)? value,
) => impl.testImageEncoder = value;

/// Renders [widget] into a [ui.Image] via an offscreen pipeline.
@Deprecated(
  'Use FloatyWidgetRenderer.toImage from '
  'package:floaty_chatheads/advanced.dart. Removed in 4.0.0.',
)
Future<ui.Image> renderWidgetToImage(
  Widget widget, {
  required double size,
  double pixelRatio = 3.0,
}) => FloatyWidgetRenderer.toImage(widget, size: size, pixelRatio: pixelRatio);

/// Renders [widget] to PNG-encoded [ByteData] via the offscreen pipeline.
@Deprecated(
  'Use FloatyWidgetRenderer.toPngByteData from '
  'package:floaty_chatheads/advanced.dart. Removed in 4.0.0.',
)
Future<ByteData> renderWidgetToPngByteData(
  Widget widget, {
  required double size,
  double pixelRatio = 3.0,
}) => FloatyWidgetRenderer.toPngByteData(
  widget,
  size: size,
  pixelRatio: pixelRatio,
);

/// Renders [widget] to raw RGBA bytes (no PNG encoding overhead).
@Deprecated(
  'Use FloatyWidgetRenderer.toRgbaByteData from '
  'package:floaty_chatheads/advanced.dart. Removed in 4.0.0.',
)
Future<({ByteData bytes, int width, int height})> renderWidgetToRgbaByteData(
  Widget widget, {
  required double size,
  double pixelRatio = 3.0,
}) => FloatyWidgetRenderer.toRgbaByteData(
  widget,
  size: size,
  pixelRatio: pixelRatio,
);

/// Renders [widget] to a PNG [Uint8List].
@Deprecated(
  'Use FloatyWidgetRenderer.toPngBytes from '
  'package:floaty_chatheads/advanced.dart. Removed in 4.0.0.',
)
Future<Uint8List> renderWidgetToBytes(
  Widget widget, {
  required double size,
  double pixelRatio = 3.0,
}) =>
    FloatyWidgetRenderer.toPngBytes(widget, size: size, pixelRatio: pixelRatio);
