import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';
import 'package:floaty_chatheads_platform_interface/src/method_channel_arguments.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MethodChannelArguments.showChatHead', () {
    test('applies defaults when the groups are left out', () {
      final args = MethodChannelArguments.showChatHead(const ChatHeadConfig());
      expect(args['entryPoint'], 'overlayMain');
      expect(args['contentWidth'], isNull);
      expect(args['notificationTitle'], isNull);
      expect(
        args['notificationVisibility'],
        NotificationVisibility.visibilityPublic.index,
      );
      expect(args['snapEdge'], SnapEdge.both.index);
      expect(args['snapMargin'], -10);
      expect(args['persistPosition'], isFalse);
      expect(args.containsKey('chatheadIconSource'), isFalse);
      expect(args.containsKey('theme'), isFalse);
    });

    test('a size preset wins over the raw content size', () {
      final args = MethodChannelArguments.showChatHead(
        const ChatHeadConfig(
          contentWidth: 10,
          contentHeight: 20,
          sizePreset: ContentSizePreset.card,
        ),
      );
      expect(args['contentWidth'], 300);
      expect(args['contentHeight'], 400);
    });

    test('serializes every configured group', () {
      final args = MethodChannelArguments.showChatHead(
        const ChatHeadConfig(
          contentWidth: 10,
          contentHeight: 20,
          assets: ChatHeadAssets.defaults(),
          notification: NotificationConfig(
            title: 'Title',
            description: 'Body',
            iconAsset: 'n.png',
            visibility: NotificationVisibility.visibilitySecret,
          ),
          snap: SnapConfig(edge: SnapEdge.left, margin: 4),
          entranceAnimation: EntranceAnimation.fade,
          theme: ChatHeadTheme(badgeColor: 1, bubbleBorderWidth: 2),
        ),
      );
      expect(args['contentWidth'], 10);
      expect(args['contentHeight'], 20);
      expect(args['chatheadIconSource'], {
        'type': 'asset',
        'path': 'assets/chatheadIcon.png',
      });
      expect(args['closeIconSource'], {
        'type': 'asset',
        'path': 'assets/close.png',
      });
      expect(args['closeBackgroundSource'], {
        'type': 'asset',
        'path': 'assets/closeBg.png',
      });
      expect(args['notificationTitle'], 'Title');
      expect(args['notificationDescription'], 'Body');
      expect(args['notificationIconAsset'], 'n.png');
      expect(
        args['notificationVisibility'],
        NotificationVisibility.visibilitySecret.index,
      );
      expect(args['snapEdge'], SnapEdge.left.index);
      expect(args['snapMargin'], 4);
      expect(args['entranceAnimation'], EntranceAnimation.fade.index);
      expect(args['theme'], {
        'badgeColor': 1,
        'badgeTextColor': null,
        'bubbleBorderColor': null,
        'bubbleBorderWidth': 2,
        'bubbleShadowColor': null,
        'closeTintColor': null,
      });
    });

    test('the theme carries the overlay palette when set', () {
      final args = MethodChannelArguments.showChatHead(
        const ChatHeadConfig(
          theme: ChatHeadTheme(overlayPalette: {'primary': 5}),
        ),
      );
      final theme = args['theme']! as Map<String, Object?>;
      expect(theme['overlayPalette'], {'primary': 5});
    });
  });
}
