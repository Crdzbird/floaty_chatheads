import 'dart:ui' as ui;

import 'package:floaty_chatheads/src/icons/require_implicit_view.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Theme, ThemeData;

final ThemeData _iconTheme = ThemeData.light();

/// Renders [widget] into a [ui.Image] via an offscreen pipeline.
///
/// The widget is laid out in a [size] x [size] logical-pixel box inside a
/// dedicated `RenderView`, `PipelineOwner` and `BuildOwner`, so the main
/// widget tree's frame budget is untouched. Rasterisation runs on the
/// engine's raster thread.
Future<ui.Image> renderWidgetToImage(
  Widget widget, {
  required double size,
  double pixelRatio = 3.0,
}) async {
  final view = requireImplicitView(WidgetsBinding.instance.platformDispatcher);
  final box = BoxConstraints.tight(Size(size, size));
  final repaintBoundary = RenderRepaintBoundary();
  final renderView =
      RenderView(
          view: view,
          child: RenderPositionedBox(
            child: RenderConstrainedBox(
              additionalConstraints: box,
              child: repaintBoundary,
            ),
          ),
        )
        ..configuration = ViewConfiguration(
          logicalConstraints: box,
          devicePixelRatio: pixelRatio,
        );
  final pipelineOwner = PipelineOwner()..rootNode = renderView;
  renderView.prepareInitialFrame();
  final focusManager = FocusManager();
  final buildOwner = BuildOwner(focusManager: focusManager);
  final rootElement = RenderObjectToWidgetAdapter<RenderBox>(
    container: repaintBoundary,
    child: Theme(
      data: _iconTheme,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(data: MediaQueryData.fromView(view), child: widget),
      ),
    ),
  ).attachToRenderTree(buildOwner);
  try {
    buildOwner.buildScope(rootElement);
    pipelineOwner
      ..flushLayout()
      ..flushCompositingBits()
      ..flushPaint();
    return await repaintBoundary.toImage(pixelRatio: pixelRatio);
  } finally {
    buildOwner.finalizeTree();
    focusManager.dispose();
  }
}
