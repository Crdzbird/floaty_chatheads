import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:floaty_chatheads/advanced.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Future<ByteData> _encode(ui.Image image, ui.ImageByteFormat format) async =>
    ByteData(image.width * image.height * 4);

void main() {
  const box = SizedBox.expand();

  group('FloatyWidgetRenderer formats', () {
    setUp(() => FloatyWidgetRenderer.testImageEncoder = _encode);

    tearDown(() => FloatyWidgetRenderer.testImageEncoder = null);

    testWidgets('toImage sizes the image by the pixel ratio', (tester) async {
      final image = await tester.runAsync(
        () => FloatyWidgetRenderer.toImage(box, size: 10, pixelRatio: 2),
      );
      expect(image?.width, equals(20));
      expect(image?.height, equals(20));
      image?.dispose();
    });

    testWidgets('toPngByteData and toPngBytes return the encoded bytes', (
      tester,
    ) async {
      final data = await tester.runAsync(
        () => FloatyWidgetRenderer.toPngByteData(box, size: 10, pixelRatio: 1),
      );
      final bytes = await tester.runAsync(
        () => FloatyWidgetRenderer.toPngBytes(box, size: 10, pixelRatio: 1),
      );
      expect(data?.lengthInBytes, equals(400));
      expect(bytes?.length, equals(400));
    });
  });
}
