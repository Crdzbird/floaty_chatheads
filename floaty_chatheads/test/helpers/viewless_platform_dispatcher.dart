import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

/// A [ui.PlatformDispatcher] whose embedder provides no implicit view.
final class ViewlessPlatformDispatcher extends Fake
    implements ui.PlatformDispatcher {
  /// Creates a dispatcher without an implicit view.
  factory ViewlessPlatformDispatcher() = ViewlessPlatformDispatcher._;

  ViewlessPlatformDispatcher._();

  @override
  ui.FlutterView? get implicitView => null;
}
