import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:floaty_chatheads_platform_interface/overlay_api.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/overlay_host_recorder.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('FloatyOverlay host calls', () {
    late OverlayHostRecorder host;

    setUp(() => host = OverlayHostRecorder()..attach());

    tearDown(() => host.detach());

    test('resizeContent sends width and height', () async {
      await FloatyOverlay.resizeContent(320, 240);
      expect(host.calls, [
        [
          'resizeContent',
          [320, 240],
        ],
      ]);
    });

    test('updateFlag sends the flag index for every flag', () async {
      for (final flag in OverlayFlag.values) {
        await FloatyOverlay.updateFlag(flag);
      }
      expect(host.calls, [
        for (final flag in OverlayFlag.values)
          [
            'updateFlag',
            [flag.index],
          ],
      ]);
    });

    test('closeOverlay sends no arguments', () async {
      await FloatyOverlay.closeOverlay();
      expect(host.calls, [
        ['closeOverlay', null],
      ]);
    });

    test('updateBadge sends the count', () async {
      await FloatyOverlay.updateBadge(7);
      expect(host.calls, [
        [
          'updateBadgeFromOverlay',
          [7],
        ],
      ]);
    });

    test('getOverlayPosition maps the typed reply', () async {
      host.reply = OverlayPositionMessage(x: 12, y: 34.5);
      final position = await FloatyOverlay.getOverlayPosition();
      expect(position, const OverlayPosition(x: 12, y: 34.5));
      expect(host.calls.single.first, 'getOverlayPosition');
    });

    test('getDebugInfo keeps string keys and maps null to empty', () async {
      host.reply = <Object?, Object?>{'fps': 60, 'visible': true, null: 'log'};
      final info = await FloatyOverlay.getDebugInfo();
      expect(info, <String, Object?>{'fps': 60, 'visible': true, '': 'log'});
      expect(host.calls.single.first, 'getDebugInfo');
    });
  });
}
