import 'dart:async';

import 'package:floaty_chatheads/src/floaty.dart';
import 'package:floaty_chatheads/src/floaty_options.dart';
import 'package:flutter/foundation.dart';

part 'controller/floaty_controller_behavior.dart';
part 'controller/floaty_controller_options.dart';

/// A [ChangeNotifier] that shows and closes the chathead for a widget's
/// lifecycle. Create it in `initState` (with `autoShow: true` to show
/// right away) and dispose it in `dispose`; rebuild with a
/// `ListenableBuilder` to follow [isActive].
final class FloatyController extends _FloatyControllerOptions
    with _FloatyControllerBehavior {
  /// Creates a controller that shows [options]; [autoShow] shows the
  /// chathead immediately.
  factory FloatyController({
    FloatyOptions options,
    bool autoShow,
    void Function(Object? data)? onData,
    void Function(Object error, StackTrace stack)? onError,
  }) = FloatyController._;

  FloatyController._({
    super.options,
    bool autoShow = false,
    super.onData,
    super.onError,
  }) {
    if (autoShow) unawaited(show());
  }
}
