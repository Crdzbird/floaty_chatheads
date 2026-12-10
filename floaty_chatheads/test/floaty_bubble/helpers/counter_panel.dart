import 'package:flutter/material.dart';

/// Counts its own taps, so a test can tell whether its state survived.
final class CounterPanel extends StatefulWidget {
  /// Creates the panel.
  const factory CounterPanel() = CounterPanel._;

  const CounterPanel._();

  @override
  State<CounterPanel> createState() => CounterPanelState();
}

/// State of [CounterPanel].
final class CounterPanelState extends State<CounterPanel> {
  /// Number of taps so far.
  int taps = 0;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () => setState(() => taps++),
    child: Text('taps $taps'),
  );
}
