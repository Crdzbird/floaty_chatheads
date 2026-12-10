import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:floaty_chatheads/src/overlay_app/compact_switch.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/counter_panel.dart';

Widget _sized(double size) => MaterialApp(
  home: Center(
    child: SizedBox.square(
      dimension: size,
      child: const CompactSwitch(
        compact: FloatyBubble(label: 'chat'),
        child: CounterPanel(),
      ),
    ),
  ),
);

void main() {
  testWidgets('keeps the panel state through a collapse', (tester) async {
    await tester.pumpWidget(_sized(300));
    await tester.tap(find.text('taps 0'));
    await tester.pump();
    await tester.pumpWidget(_sized(64));
    expect(find.text('taps 1'), findsNothing);
    expect(find.text('taps 1', skipOffstage: false), findsOneWidget);
    await tester.pumpWidget(_sized(300));
    expect(find.text('taps 1'), findsOneWidget);
  });

  testWidgets('mounts the panel before the first expand', (tester) async {
    await tester.pumpWidget(_sized(64));
    expect(find.byType(CounterPanel, skipOffstage: false), findsOneWidget);
    final size = tester.getSize(find.byType(CounterPanel, skipOffstage: false));
    expect(
      size.width,
      lessThanOrEqualTo(CompactSwitch.fallbackPanelSize.width),
    );
  });
}
