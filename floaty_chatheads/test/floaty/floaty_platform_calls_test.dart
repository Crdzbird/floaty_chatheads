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

    test('close delegates to platform', () async {
      when(() => platform.closeChatHead()).thenAnswer((_) async {});
      await Floaty.close();
      verify(() => platform.closeChatHead()).called(1);
    });

    test('isActive delegates to platform', () async {
      when(() => platform.isActive()).thenAnswer((_) async => false);
      expect(await Floaty.isActive(), isFalse);
    });

    test('addChatHead delegates to platform', () async {
      when(() => platform.addChatHead(any())).thenAnswer((_) async {});
      await Floaty.addChatHead(id: 'bubble1');
      verify(() => platform.addChatHead(any())).called(1);
    });

    test('removeChatHead delegates to platform', () async {
      when(() => platform.removeChatHead(any())).thenAnswer((_) async {});
      await Floaty.removeChatHead('bubble1');
      verify(() => platform.removeChatHead('bubble1')).called(1);
    });

    test('updateBadge delegates to platform', () async {
      when(() => platform.updateBadge(any())).thenAnswer((_) async {});
      await Floaty.updateBadge(5);
      verify(() => platform.updateBadge(5)).called(1);
    });

    test('expand delegates to platform', () async {
      when(() => platform.expandChatHead()).thenAnswer((_) async {});
      await Floaty.expand();
      verify(() => platform.expandChatHead()).called(1);
    });

    test('collapse delegates to platform', () async {
      when(() => platform.collapseChatHead()).thenAnswer((_) async {});
      await Floaty.collapse();
      verify(() => platform.collapseChatHead()).called(1);
    });
  });
}
