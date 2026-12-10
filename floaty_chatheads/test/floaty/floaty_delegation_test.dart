import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/chatheads_harness.dart';
import '../helpers/mock_floaty_chatheads_platform.dart';
import '../helpers/reset_floaty.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  useSyntheticImageEncoder();

  group('Floaty', () {
    late MockFloatyChatheadsPlatform platform;

    setUp(() => platform = installMockChatheadsPlatform());

    setUpAll(registerChatheadsFallbacks);

    tearDown(resetFloaty);

    test('checkPermission delegates to platform', () async {
      when(() => platform.checkPermission()).thenAnswer((_) async => true);
      expect(await Floaty.checkPermission(), isTrue);
      verify(() => platform.checkPermission()).called(1);
    });

    test('requestPermission delegates to platform', () async {
      when(() => platform.requestPermission()).thenAnswer((_) async => true);
      expect(await Floaty.requestPermission(), isTrue);
    });

    test('showWith delegates to platform', () async {
      when(() => platform.showChatHead(any())).thenAnswer((_) async {});
      await Floaty.showWith();
      verify(() => platform.showChatHead(any())).called(1);
    });

    test('showWith passes config correctly', () async {
      when(() => platform.showChatHead(any())).thenAnswer((_) async {});
      await Floaty.showWith(
        const FloatyOptions(
          entryPoint: 'myOverlay',
          contentWidth: 300,
          contentHeight: 400,
          debugMode: true,
          snap: SnapConfig(edge: SnapEdge.left),
        ),
      );
      final captured = verify(
        () => platform.showChatHead(captureAny()),
      ).captured;
      final config = captured.first as ChatHeadConfig;
      expect(config.entryPoint, equals('myOverlay'));
      expect(config.contentWidth, equals(300));
      expect(config.contentHeight, equals(400));
      expect(config.debugMode, isTrue);
      expect(config.sizePreset, isNull);
      expect(config.snap?.edge, equals(SnapEdge.left));
    });

    test('showWith defaults panelAnchor to below', () async {
      when(() => platform.showChatHead(any())).thenAnswer((_) async {});
      await Floaty.showWith();
      final captured = verify(
        () => platform.showChatHead(captureAny()),
      ).captured;
      final config = captured.first as ChatHeadConfig;
      expect(config.panelAnchor, equals(PanelAnchor.below));
    });
  });
}
