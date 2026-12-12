import 'package:floaty_chatheads_android/src/add_chat_head_config_mapper.dart';
import 'package:floaty_chatheads_android/src/generated/floaty_chatheads_api.g.dart'
    as pigeon;
import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AddChatHeadConfigMapper', () {
    test('prefers iconSource over iconAsset', () {
      final message = const AddChatHeadConfig(
        id: 'a',
        iconAsset: 'assets/fallback.png',
        iconSource: IconSource.network('https://example.com/a.png'),
      ).toPigeonAddConfig();

      expect(message.id, 'a');
      expect(message.iconAsset, 'assets/fallback.png');
      expect(message.iconSource?.type, pigeon.IconSourceTypeMessage.network);
      expect(message.iconSource?.path, 'https://example.com/a.png');
    });

    test('wraps iconAsset as an asset source when iconSource is unset', () {
      final message = const AddChatHeadConfig(
        id: 'b',
        iconAsset: 'assets/b.png',
      ).toPigeonAddConfig();

      expect(message.iconSource?.type, pigeon.IconSourceTypeMessage.asset);
      expect(message.iconSource?.path, 'assets/b.png');
    });

    test('copies the label', () {
      final message = const AddChatHeadConfig(
        id: 'd',
        label: 'Chat with Ana',
      ).toPigeonAddConfig();

      expect(message.label, 'Chat with Ana');
    });

    test('sends no icon when neither iconSource nor iconAsset is set', () {
      final message = const AddChatHeadConfig(id: 'c').toPigeonAddConfig();

      expect(message.id, 'c');
      expect(message.iconAsset, isNull);
      expect(message.iconSource, isNull);
      expect(message.label, isNull);
    });
  });
}
