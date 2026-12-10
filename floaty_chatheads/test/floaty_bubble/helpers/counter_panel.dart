import 'package:material_ui/material_ui.dart';

part 'counter_panel_state.dart';

/// Counts its own taps, so a test can tell whether its state survived.
final class CounterPanel extends StatefulWidget {
  /// Creates the panel.
  const factory() = CounterPanel._;

  const new _();

  @override
  State<CounterPanel> createState() => _CounterPanelState();
}
