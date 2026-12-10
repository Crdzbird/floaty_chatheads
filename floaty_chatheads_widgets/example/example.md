# Floaty Chatheads Widgets Example

A mini player overlay that the main app drives with `Floaty.send`. The
full demo, with a playlist and live progress, is the Mini Player page of
the [floaty_chatheads example app](https://github.com/crdzbird/floaty_chatheads/tree/main/floaty_chatheads/example).

```dart
import 'dart:async';

import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:floaty_chatheads_widgets/floaty_chatheads_widgets.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(
  const MaterialApp(
    home: Scaffold(
      body: Center(
        child: ElevatedButton(onPressed: showPlayer, child: Text('Play')),
      ),
    ),
  ),
);

Future<void> showPlayer() async {
  await Floaty.showWith(const FloatyOptions(size: ContentSizePreset.compact));
  await Floaty.send({'title': 'Midnight City', 'isPlaying': true});
}

@pragma('vm:entry-point')
void overlayMain() => FloatyOverlayApp.run(const PlayerOverlay());

class PlayerOverlay extends StatefulWidget {
  const PlayerOverlay({super.key});

  @override
  State<PlayerOverlay> createState() => _PlayerOverlayState();
}

class _PlayerOverlayState extends State<PlayerOverlay> {
  late final StreamSubscription<Object?> _subscription;
  String _title = 'No track';
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _subscription = FloatyOverlay.onData.listen((data) {
      if (data is! Map || !mounted) return;
      setState(() {
        _title = '${data['title'] ?? _title}';
        _isPlaying = data['isPlaying'] == true;
      });
    });
  }

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FloatyMiniPlayer(
    title: _title,
    isPlaying: _isPlaying,
    onPlayPause: () => unawaited(FloatyOverlay.shareData({'action': 'toggle'})),
    onClose: () => unawaited(FloatyOverlay.closeOverlay()),
  );
}
```
