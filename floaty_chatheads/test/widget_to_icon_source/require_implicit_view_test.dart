import 'package:floaty_chatheads/src/icons/require_implicit_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/viewless_platform_dispatcher.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('requireImplicitView', () {
    testWidgets('returns the implicit view when one exists', (tester) async {
      final dispatcher = tester.binding.platformDispatcher;
      expect(requireImplicitView(dispatcher), same(dispatcher.implicitView));
    });

    test('throws a StateError when there is no implicit view', () {
      expect(
        () => requireImplicitView(ViewlessPlatformDispatcher()),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            contains('implicit FlutterView'),
          ),
        ),
      );
    });
  });
}
