import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:flutter/material.dart';

part 'panel/floaty_panel_bubble.dart';
part 'panel/floaty_panel_card.dart';
part 'panel/floaty_panel_header.dart';

/// A pre-built styled container for the overlay side.
///
/// Wraps your content in a Material card with an optional title and a
/// close button that calls [FloatyOverlay.closeOverlay]:
///
/// ```dart
/// FloatyOverlayApp.run(
///   const FloatySimplePanel(title: 'Inbox', child: Text('3 new messages')),
/// );
/// ```
///
/// Laid out smaller than [compactSize] on either axis, as in the collapsed
/// iOS bubble, the panel draws a round bubble with the first letter of
/// [title] instead.
///
/// For richer pre-built overlays see [FloatyMiniPlayer] and
/// [FloatyNotificationCard].
final class FloatySimplePanel extends StatelessWidget {
  /// Creates a panel around [child].
  const factory FloatySimplePanel({
    required Widget child,
    Key? key,
    String? title,
    EdgeInsetsGeometry padding,
    double elevation,
    BorderRadius borderRadius,
    Color? backgroundColor,
    bool showCloseButton,
    VoidCallback? onClose,
  }) = FloatySimplePanel._;

  const FloatySimplePanel._({
    required this.child,
    super.key,
    this.title,
    this.padding = const EdgeInsets.all(16),
    this.elevation = 8,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
    this.backgroundColor,
    this.showCloseButton = true,
    this.onClose,
  });

  /// Content rendered inside the panel.
  final Widget child;

  /// Optional title shown in a header row above [child].
  final String? title;

  /// Inset around [child]. Defaults to 16 dp on all sides.
  final EdgeInsetsGeometry padding;

  /// Card shadow elevation. Defaults to 8.
  final double elevation;

  /// Corner radius of the card.
  final BorderRadius borderRadius;

  /// Card background color. Defaults to the theme's `cardColor`.
  final Color? backgroundColor;

  /// Whether to render the close icon. Defaults to `true`; with `false`
  /// the header shows only the [title], or nothing when it is null.
  final bool showCloseButton;

  /// Called when the close icon is tapped. Defaults to
  /// [FloatyOverlay.closeOverlay].
  final VoidCallback? onClose;

  /// Below this width or height the panel draws as a compact bubble.
  static const double compactSize = 120;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) =>
        constraints.maxWidth < compactSize ||
            constraints.maxHeight < compactSize
        ? _PanelBubble(title: title, color: backgroundColor)
        : _PanelCard(panel: this),
  );
}
