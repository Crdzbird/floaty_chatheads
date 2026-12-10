import 'package:floaty_chatheads/src/widget_to_icon_source.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => testImageEncoder = null);

  group('renderWidgetToRgbaByteData without a test encoder', () {
    testWidgets('encodes through ui.Image.toByteData', (tester) async {
      final result = await tester.runAsync(
        () => renderWidgetToRgbaByteData(
          const SizedBox(width: 4, height: 4),
          size: 4,
          pixelRatio: 1,
        ),
      );
      expect(result?.width, 4);
      expect(result?.height, 4);
      expect(result?.bytes.lengthInBytes, 4 * 4 * 4);
    });
  });
}
