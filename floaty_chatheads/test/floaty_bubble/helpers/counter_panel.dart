import 'package:flutter/material.dart';

part 'counter_panel_state.dart';

/// Counts its own taps, so a test can tell whether its state survived.
final class CounterPanel extends StatefulWidget {
  /// Creates the panel.
  const factory CounterPanel() = CounterPanel._;

  const CounterPanel._();

  @override
  State<CounterPanel> createState() => _CounterPanelState();
}
