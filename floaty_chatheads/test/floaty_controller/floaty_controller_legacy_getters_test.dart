import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the deprecated FloatyController getters read the options', () {
    const options = FloatyOptions(
      entryPoint: 'overlay',
      entryPointLibrary: 'package:app/overlay.dart',
      size: ContentSizePreset.halfScreen,
      contentWidth: 200,
      contentHeight: 300,
      panelAnchor: PanelAnchor.auto,
      entranceAnimation: EntranceAnimation.pop,
      flag: OverlayFlag.clickThrough,
      enableDrag: false,
      theme: ChatHeadTheme(badgeColor: 0xFF123456),
      snap: SnapConfig(edge: SnapEdge.left),
      assets: ChatHeadAssets(
        icon: IconSource.asset('assets/icon.png'),
        closeIcon: IconSource.asset('assets/close.png'),
        closeBackground: IconSource.asset('assets/close_bg.png'),
      ),
      notification: NotificationConfig(title: 'Floaty'),
      autoLaunchOnBackground: true,
      persistOnAppClose: true,
      debugMode: true,
    );
    final controller = FloatyController(options: options);
    addTearDown(controller.dispose);

    expect(controller.entryPoint, options.entryPoint);
    expect(controller.entryPointLibrary, options.entryPointLibrary);
    expect(controller.contentWidth, options.contentWidth);
    expect(controller.contentHeight, options.contentHeight);
    expect(controller.sizePreset, options.size);
    expect(controller.theme, options.theme);
    expect(controller.flag, options.flag);
    expect(controller.enableDrag, options.enableDrag);
    expect(controller.entranceAnimation, options.entranceAnimation);
    expect(controller.panelAnchor, options.panelAnchor);
    expect(controller.autoLaunchOnBackground, options.autoLaunchOnBackground);
    expect(controller.persistOnAppClose, options.persistOnAppClose);
    expect(controller.debugMode, options.debugMode);
    expect(controller.assets, options.assets);
    expect(controller.notification, options.notification);
    expect(controller.snap, options.snap);
  });
}
