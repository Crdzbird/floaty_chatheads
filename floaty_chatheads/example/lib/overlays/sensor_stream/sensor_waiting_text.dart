import 'package:material_ui/material_ui.dart';

/// Grey "Waiting..." text shown until a sensor stream delivers data.
final class SensorWaitingText extends StatelessWidget {
  /// Creates the waiting text.
  const factory({Key? key}) = SensorWaitingText._;

  const new _({super.key});

  @override
  Widget build(BuildContext context) {
    return const Text(
      'Waiting...',
      style: TextStyle(fontSize: 10, color: Colors.grey),
    );
  }
}
