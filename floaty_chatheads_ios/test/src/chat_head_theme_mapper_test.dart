import 'package:floaty_chatheads_ios/src/chat_head_theme_mapper.dart';
import 'package:floaty_chatheads_ios/src/generated/floaty_chatheads_api.g.dart'
    as pigeon;
import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ChatHeadThemeMapper', () {
    test('forwards every field', () {
      const theme = ChatHeadTheme(
        badgeColor: 0xFFFF0000,
        badgeTextColor: 0xFFFFFFFF,
        bubbleBorderColor: 0xFF00FF00,
        bubbleBorderWidth: 2.5,
        bubbleShadowColor: 0x80000000,
        closeTintColor: 0xFF0000FF,
        overlayPalette: <String, int>{'primary': 1, 'surface': 2},
      );
      expect(
        theme.toPigeonTheme(),
        pigeon.ChatHeadThemeMessage(
          badgeColor: 0xFFFF0000,
          badgeTextColor: 0xFFFFFFFF,
          bubbleBorderColor: 0xFF00FF00,
          bubbleBorderWidth: 2.5,
          bubbleShadowColor: 0x80000000,
          closeTintColor: 0xFF0000FF,
          overlayPalette: <String?, int?>{'primary': 1, 'surface': 2},
        ),
      );
    });

    test('copies the palette into a new map', () {
      const palette = <String, int>{'primary': 7};
      final message = const ChatHeadTheme(
        overlayPalette: palette,
      ).toPigeonTheme();
      expect(message.overlayPalette, isNot(same(palette)));
      message.overlayPalette!['secondary'] = 8;
      expect(palette, <String, int>{'primary': 7});
    });

    test('leaves unset fields null', () {
      expect(
        const ChatHeadTheme().toPigeonTheme(),
        pigeon.ChatHeadThemeMessage(),
      );
    });
  });
}
