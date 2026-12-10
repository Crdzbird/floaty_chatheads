import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:floaty_chatheads/src/overlay_app/compact_switch.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _sized(double size) => MaterialApp(
  home: Center(
    child: SizedBox.square(
      dimension: size,
      child: const CompactSwitch(
        compact: FloatyBubble(label: 'chat'),
        child: Text('panel'),
      ),
    ),
  ),
);

void main() {
  testWidgets('draws the bubble at bubble size', (tester) async {
    await tester.pumpWidget(_sized(64));
    expect(find.text('C'), findsOneWidget);
    expect(find.text('panel'), findsNothing);
  });

  testWidgets('draws the child at panel size', (tester) async {
    await tester.pumpWidget(_sized(300));
    expect(find.text('panel'), findsOneWidget);
    expect(find.byType(FloatyBubble), findsNothing);
  });

  testWidgets('shows a chat icon without a label', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: SizedBox.square(dimension: 64, child: FloatyBubble()),
      ),
    );
    expect(find.byIcon(Icons.chat_bubble), findsOneWidget);
  });
}
