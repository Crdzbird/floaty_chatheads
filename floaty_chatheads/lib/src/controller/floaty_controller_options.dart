part of '../floaty_controller.dart';

/// The configuration of [FloatyController].
abstract base class _FloatyControllerOptions extends ChangeNotifier {
  _FloatyControllerOptions({
    this.options = const FloatyOptions(),
    this.onData,
    this.onError,
  });

  /// What [FloatyController.show] shows.
  final FloatyOptions options;

  /// Callback invoked when data arrives from the overlay.
  final void Function(Object? data)? onData;

  /// Callback invoked when an error occurs during show/close.
  final void Function(Object error, StackTrace stack)? onError;
}
