import 'package:floaty_chatheads/src/widgets/floaty_bubble.dart';
import 'package:flutter/widgets.dart';

/// Shows [compact] while laid out smaller than [FloatyBubble.compactSize]
/// on either axis, and [child] otherwise.
final class CompactSwitch extends StatelessWidget {
  /// Creates a switch between [compact] and [child].
  const factory CompactSwitch({
    required Widget compact,
    required Widget child,
    Key? key,
  }) = CompactSwitch._;

  const CompactSwitch._({
    required this.compact,
    required this.child,
    super.key,
  });

  /// Drawn at bubble size.
  final Widget compact;

  /// Drawn at panel size.
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) =>
        constraints.maxWidth < FloatyBubble.compactSize ||
            constraints.maxHeight < FloatyBubble.compactSize
        ? compact
        : child,
  );
}
