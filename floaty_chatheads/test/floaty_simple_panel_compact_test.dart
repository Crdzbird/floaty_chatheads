import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('FloatySimplePanel at bubble size', () {
    Future<void> pumpSized(WidgetTester tester, Widget panel) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(child: SizedBox.square(dimension: 60, child: panel)),
        ),
      );
    }

    testWidgets('draws the first letter of the title', (tester) async {
      await pumpSized(
        tester,
        const FloatySimplePanel(title: 'inbox', child: Text('payload')),
      );
      expect(find.text('I'), findsOneWidget);
      expect(find.text('payload'), findsNothing);
      expect(find.byIcon(Icons.close), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('draws a chat icon without a title', (tester) async {
      await pumpSized(tester, const FloatySimplePanel(child: Text('payload')));
      expect(find.byIcon(Icons.chat_bubble), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('draws the full panel at panel size', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Center(
            child: SizedBox(
              width: 300,
              height: 300,
              child: FloatySimplePanel(child: Text('payload')),
            ),
          ),
        ),
      );
      expect(find.text('payload'), findsOneWidget);
    });
  });
}
