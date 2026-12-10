import 'package:flutter/widgets.dart';

/// An action button displayed inside a `FloatyNotificationCard`.
@Deprecated('Moves to a separate package in 4.0.0.')
final class FloatyNotificationAction {
  /// Creates an action labelled [label] that runs [onPressed].
  @Deprecated('Moves to a separate package in 4.0.0.')
  const factory({required String label, required VoidCallback onPressed}) =
      FloatyNotificationAction._;

  @Deprecated('Moves to a separate package in 4.0.0.')
  const new _({required this.label, required this.onPressed});

  /// The button label text.
  final String label;

  /// Callback when the button is pressed.
  final VoidCallback onPressed;
}
