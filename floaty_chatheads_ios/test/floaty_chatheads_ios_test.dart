import 'package:floaty_chatheads_ios/floaty_chatheads_ios.dart';
import 'package:floaty_chatheads_ios/src/generated/floaty_chatheads_api.g.dart'
    as pigeon;
import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/pigeon_host_mock.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const overlay = BasicMessageChannel<Object?>(
    FloatyChannels.messenger,
    FloatyChannels.codec,
  );

  void answerPings(Object? reply) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockDecodedMessageHandler<Object?>(overlay, (_) async => reply);
  }

  group('FloatyChatheadsIOS', () {
    late FloatyChatheadsPlatform original;
    late PigeonHostMock host;

    setUp(() {
      original = FloatyChatheadsPlatform.instance;
      host = PigeonHostMock()..install();
      answerPings(FloatyChannels.pong);
    });

    tearDown(() {
      FloatyChatheadsPlatform.instance = original;
      host.uninstall();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockDecodedMessageHandler<Object?>(overlay, null);
    });

    pigeon.ChatHeadConfig sentConfig() =>
        host.calls.last.value.single! as pigeon.ChatHeadConfig;

    test('can be registered', () {
      FloatyChatheadsIOS.registerWith();
      expect(FloatyChatheadsPlatform.instance, isA<FloatyChatheadsIOS>());
    });

    test('showChatHead maps panelAnchor into the Pigeon message', () async {
      await FloatyChatheadsIOS().showChatHead(
        const ChatHeadConfig(panelAnchor: PanelAnchor.auto),
      );
      expect(sentConfig().panelAnchor, pigeon.PanelAnchorMessage.auto);

      await FloatyChatheadsIOS().showChatHead(const ChatHeadConfig());
      expect(sentConfig().panelAnchor, pigeon.PanelAnchorMessage.below);
      expect(sentConfig().entryPointLibrary, isNull);
      expect(sentConfig().theme, isNull);

      await FloatyChatheadsIOS().showChatHead(
        const ChatHeadConfig(entryPointLibrary: 'package:app/overlay.dart'),
      );
      expect(sentConfig().entryPointLibrary, 'package:app/overlay.dart');
    });

    test('showChatHead forwards the theme', () async {
      await FloatyChatheadsIOS().showChatHead(
        const ChatHeadConfig(theme: ChatHeadTheme(badgeColor: 0xFF123456)),
      );
      expect(sentConfig().theme?.badgeColor, 0xFF123456);
    });

    test('showChatHead closes the overlay when it never answers', () async {
      answerPings('not-a-pong');
      await expectLater(
        FloatyChatheadsIOS().showChatHead(
          const ChatHeadConfig(readyTimeout: Duration(milliseconds: 50)),
        ),
        throwsA(isA<FloatyOverlayNotReadyException>()),
      );
      expect(host.methods, <String>['showChatHead', 'closeChatHead']);
    });

    test('showChatHead skips the readiness check for a zero timeout', () async {
      answerPings('not-a-pong');
      await FloatyChatheadsIOS().showChatHead(
        const ChatHeadConfig(readyTimeout: Duration.zero),
      );
      expect(host.methods, <String>['showChatHead']);
    });
  });
}
