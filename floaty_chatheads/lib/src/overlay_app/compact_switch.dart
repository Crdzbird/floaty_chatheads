import 'package:floaty_chatheads/src/widgets/floaty_bubble.dart';
import 'package:flutter/widgets.dart';

part 'compact_switch_state.dart';

/// Shows [compact] while laid out smaller than [FloatyBubble.compactSize]
/// on either axis, and [child] otherwise.
///
/// [child] stays mounted while [compact] shows, so its state and its
/// listeners survive a collapse. It is laid out at the last panel size,
/// hidden, kept out of hit testing and has its tickers paused.
final class CompactSwitch extends StatefulWidget {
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

  /// Size [child] is laid out at before the first panel-sized layout.
  static const Size fallbackPanelSize = Size(300, 400);

  @override
  State<CompactSwitch> createState() => _CompactSwitchState();
}
