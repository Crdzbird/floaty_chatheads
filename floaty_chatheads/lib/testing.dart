/// Testing utilities for floaty_chatheads.
///
/// Import this in your test files:
///
/// ```dart
/// import 'package:floaty_chatheads/testing.dart';
/// ```
///
/// Provides:
/// - `FakeFloatyPlatform` -- drop-in replacement for the platform instance
/// - `FakeOverlayDataSource` -- simulates overlay lifecycle events and data
/// - `FloatyWidgetRenderer.testImageEncoder` -- synthetic image bytes for
///   widget icon rendering, which the test harness cannot rasterise
library;

export 'src/icons/floaty_widget_renderer.dart';
export 'src/testing.dart';
