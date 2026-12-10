part of 'compact_switch.dart';

final class _CompactSwitchState extends State<CompactSwitch> {
  Size _panelSize = CompactSwitch.fallbackPanelSize;

  bool _isCompact(BoxConstraints constraints) =>
      constraints.maxWidth < FloatyBubble.compactSize ||
      constraints.maxHeight < FloatyBubble.compactSize;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final compact = _isCompact(constraints);
      if (!compact &&
          constraints.hasBoundedWidth &&
          constraints.hasBoundedHeight) {
        _panelSize = constraints.biggest;
      }
      return Stack(
        fit: StackFit.expand,
        children: [
          Offstage(
            offstage: compact,
            child: TickerMode(
              enabled: !compact,
              child: OverflowBox(
                alignment: Alignment.topLeft,
                minWidth: compact ? _panelSize.width : constraints.minWidth,
                maxWidth: compact ? _panelSize.width : constraints.maxWidth,
                minHeight: compact ? _panelSize.height : constraints.minHeight,
                maxHeight: compact ? _panelSize.height : constraints.maxHeight,
                child: widget.child,
              ),
            ),
          ),
          if (compact) widget.compact,
        ],
      );
    },
  );
}
