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
      expect(fake.lastAddConfig?.label, isNull);
    });

    test('addChatHead passes the label to the platform', () async {
      await Floaty.addChatHead(id: 'ana', label: 'Chat with Ana');
      expect(
        fake.lastAddConfig,
        equals(const AddChatHeadConfig(id: 'ana', label: 'Chat with Ana')),
      );
    });

    test('removeChatHead delegates to the platform', () async {
      await Floaty.removeChatHead('alice');
      expect(fake.lastRemovedId, equals('alice'));
    });

    test('FloatyController defaults to const FloatyOptions()', () {
      final controller = FloatyController();
      expect(controller.options, equals(const FloatyOptions()));
      controller.dispose();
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
  });
}
