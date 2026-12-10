import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:floaty_chatheads/testing.dart';
import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Floaty.showWith', () {
    late FakeFloatyPlatform fake;

    setUp(() {
      fake = FakeFloatyPlatform();
      FloatyChatheadsPlatform.instance = fake;
    });

    tearDown(FloatyChatheads.dispose);

    Future<ChatHeadConfig?> legacy() async {
      await Floaty.show(
        entryPoint: 'chat',
        entryPointLibrary: 'package:app/overlay.dart',
        title: 'Chat',
        size: ContentSizePreset.halfScreen,
        panelAnchor: PanelAnchor.auto,
        entranceAnimation: EntranceAnimation.pop,
        flag: OverlayFlag.clickThrough,
        enableDrag: false,
        theme: const ChatHeadTheme(badgeColor: 0xFFFF0000),
        snap: const SnapConfig(edge: SnapEdge.left),
        autoLaunchOnBackground: true,
        persistOnAppClose: true,
        debugMode: true,
        readyTimeout: const Duration(seconds: 3),
        keepEngineWarm: const Duration(minutes: 1),
      );
      return fake.lastConfig;
    }

    test('maps to the same config as the named-parameter show', () async {
      final expected = await legacy();
      fake.reset();
      final shown = await Floaty.showWith(
        const FloatyOptions(
          entryPoint: 'chat',
          entryPointLibrary: 'package:app/overlay.dart',
          title: 'Chat',
          size: ContentSizePreset.halfScreen,
          panelAnchor: PanelAnchor.auto,
          entranceAnimation: EntranceAnimation.pop,
          flag: OverlayFlag.clickThrough,
          enableDrag: false,
          theme: ChatHeadTheme(badgeColor: 0xFFFF0000),
          snap: SnapConfig(edge: SnapEdge.left),
          autoLaunchOnBackground: true,
          persistOnAppClose: true,
          debugMode: true,
          readyTimeout: Duration(seconds: 3),
          keepEngineWarm: Duration(minutes: 1),
        ),
      );
      expect(shown, isTrue);
      expect(fake.lastConfig, equals(expected));
      expect(fake.lastConfig?.notification?.title, equals('Chat'));
    });

    test('a bare call matches a bare named-parameter show', () async {
      await Floaty.show();
      final expected = fake.lastConfig;
      fake.reset();
      await Floaty.showWith();
      expect(fake.lastConfig, equals(expected));
    });

    test('explicit dimensions drop the size preset', () async {
      await Floaty.showWith(const FloatyOptions(contentWidth: 320));
      expect(fake.lastConfig?.sizePreset, isNull);
      expect(fake.lastConfig?.contentWidth, equals(320));
    });

    test('returns false without showing when permission is denied', () async {
      fake.permissionGranted = false;
      expect(await Floaty.showWith(), isFalse);
      expect(fake.showChatHeadCalled, isFalse);
    });

    test('toggleWith shows when closed and closes when open', () async {
      const options = FloatyOptions(entryPoint: 'chat');
      expect(await Floaty.toggleWith(options), isTrue);
      expect(fake.lastConfig?.entryPoint, equals('chat'));
      expect(await Floaty.toggleWith(options), isFalse);
      expect(fake.closeChatHeadCalled, isTrue);
    });
  });
}
