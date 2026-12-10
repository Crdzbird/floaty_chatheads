import 'package:floaty_chatheads_example/main.dart' as app;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('opens the gallery and the basic example', (tester) async {
    app.main();
    await tester.pumpAndSettle();
    expect(find.text('Floaty Chathead Examples'), findsOneWidget);
    await tester.tap(find.text('Basic (Original)'));
    await tester.pumpAndSettle();
    expect(find.text('Show Chathead'), findsOneWidget);
  });
}
