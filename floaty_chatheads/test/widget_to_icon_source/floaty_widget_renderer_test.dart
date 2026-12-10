import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:floaty_chatheads/advanced.dart';
import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Future<ByteData> _encode(ui.Image image, ui.ImageByteFormat format) async =>
    ByteData(image.width * image.height * 4);

void main() {
  group('FloatyWidgetRenderer', () {
    tearDown(() => FloatyWidgetRenderer.testImageEncoder = null);

    test('shares the encoder override with the deprecated variable', () {
      FloatyWidgetRenderer.testImageEncoder = _encode;
      expect(testImageEncoder, same(_encode));
      testImageEncoder = null;
      expect(FloatyWidgetRenderer.testImageEncoder, isNull);
    });

    testWidgets('renders RGBA bytes through the override', (tester) async {
      FloatyWidgetRenderer.testImageEncoder = _encode;
      final result = await tester.runAsync(
        () => FloatyWidgetRenderer.toRgbaByteData(
          const SizedBox.expand(),
          size: 10,
          pixelRatio: 1,
        ),
      );
      expect(result?.width, equals(10));
      expect(result?.bytes.lengthInBytes, equals(400));
    });
  });
}
