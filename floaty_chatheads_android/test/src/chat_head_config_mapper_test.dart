import 'package:floaty_chatheads_android/src/chat_head_config_mapper.dart';
import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ChatHeadConfigMapper', () {
    test('maps the semantics', () {
      final message = const ChatHeadConfig(
        semantics: ChatHeadSemantics(label: 'Support chat', badge: '{count}'),
      ).toPigeonConfig();

      expect(message.semantics?.label, 'Support chat');
      expect(message.semantics?.badge, '{count}');
      expect(message.semantics?.hint, isNull);
    });

    test('sends no semantics when unset', () {
      final message = const ChatHeadConfig().toPigeonConfig();

      expect(message.semantics, isNull);
    });
  });
}
