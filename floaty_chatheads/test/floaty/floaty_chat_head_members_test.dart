import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:floaty_chatheads/testing.dart';
import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Floaty chathead members', () {
    late FakeFloatyPlatform fake;

    setUp(() {
      fake = FakeFloatyPlatform();
      FloatyChatheadsPlatform.instance = fake;
    });

    test('addChatHead delegates to the platform', () async {
      await Floaty.addChatHead(
        id: 'alice',
        iconSource: const IconSource.asset('assets/alice.png'),
      );
      expect(fake.lastAddConfig?.id, equals('alice'));
      expect(
        (fake.lastAddConfig?.iconSource as AssetIconSource?)?.path,
        equals('assets/alice.png'),
      );
    });

    test('removeChatHead delegates to the platform', () async {
      await Floaty.removeChatHead('alice');
      expect(fake.lastRemovedId, equals('alice'));
    });

    test('the deprecated FloatyChatheads members still delegate', () async {
      await FloatyChatheads.addChatHead(id: 'bob');
      await FloatyChatheads.removeChatHead('bob');
      expect(fake.lastAddConfig?.id, equals('bob'));
      expect(fake.lastRemovedId, equals('bob'));
    });

    test('FloatyController shows the options it was given', () async {
      final controller = FloatyController(
        options: const FloatyOptions(entryPoint: 'chat', title: 'Chat'),
      );
      expect(await controller.show(), isTrue);
      expect(fake.lastConfig?.entryPoint, equals('chat'));
      expect(fake.lastConfig?.notification?.title, equals('Chat'));
      expect(controller.options.title, equals('Chat'));
      controller.dispose();
    });

    test('legacy FloatyController parameters become options', () {
      final controller = FloatyController(entryPoint: 'legacy');
      expect(controller.options.entryPoint, equals('legacy'));
      expect(controller.entryPoint, equals('legacy'));
      controller.dispose();
    });
  });
}
