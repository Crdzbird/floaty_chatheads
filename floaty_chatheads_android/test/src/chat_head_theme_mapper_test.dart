import 'package:floaty_chatheads_android/src/chat_head_theme_mapper.dart';
import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ChatHeadThemeMapper', () {
    test('copies every field and the overlay palette', () {
      final message = const ChatHeadTheme(
        badgeColor: 1,
        badgeTextColor: 2,
        bubbleBorderColor: 3,
        bubbleBorderWidth: 4.5,
        bubbleShadowColor: 5,
        closeTintColor: 6,
        overlayPalette: <String, int>{'primary': 7},
      ).toPigeonTheme();

      expect(message.badgeColor, 1);
      expect(message.badgeTextColor, 2);
      expect(message.bubbleBorderColor, 3);
      expect(message.bubbleBorderWidth, 4.5);
      expect(message.bubbleShadowColor, 5);
      expect(message.closeTintColor, 6);
      expect(message.overlayPalette, <String?, int?>{'primary': 7});
    });

    test('leaves unset fields and the palette null', () {
      final message = const ChatHeadTheme().toPigeonTheme();

      expect(message.badgeColor, isNull);
      expect(message.bubbleBorderWidth, isNull);
      expect(message.closeTintColor, isNull);
      expect(message.overlayPalette, isNull);
    });
  });
}
