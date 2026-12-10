part of 'counter_panel.dart';

final class _CounterPanelState extends State<CounterPanel> {
  int taps = 0;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () => setState(() => taps++),
    child: Text('taps $taps'),
  );
}
