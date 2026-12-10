import 'dart:ui' as ui;

/// Returns the implicit view of [dispatcher], or throws a [StateError]
/// when the embedder provides none.
ui.FlutterView requireImplicitView(ui.PlatformDispatcher dispatcher) {
  final view = dispatcher.implicitView;
  if (view != null) return view;
  throw StateError(
    'widgetToIconSource requires an implicit FlutterView. '
    'Ensure WidgetsFlutterBinding is initialised.',
  );
}
