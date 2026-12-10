part of '../floaty_simple_panel.dart';

final class _PanelCard extends StatelessWidget {
  const _PanelCard({required this.panel});

  final FloatySimplePanel panel;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: Card(
      margin: EdgeInsets.zero,
      elevation: panel.elevation,
      color: panel.backgroundColor,
      shape: RoundedRectangleBorder(borderRadius: panel.borderRadius),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (panel.title != null || panel.showCloseButton)
            _PanelHeader(
              title: panel.title,
              showCloseButton: panel.showCloseButton,
              onClose: panel.onClose ?? FloatyOverlay.closeOverlay,
            ),
          Padding(padding: panel.padding, child: panel.child),
        ],
      ),
    ),
  );
}
