# Floaty Chatheads Example

## Basic chathead with two-way messaging

```dart
import 'dart:async';

import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const MaterialApp(home: BasicExample()));

/// Overlay entry point. It must be top level and kept by the compiler.
@pragma('vm:entry-point')
void overlayMain() => FloatyOverlayApp.run(
  const OverlayContent(),
  bubble: const FloatyBubble(label: 'Basic'),
);

class BasicExample extends StatefulWidget {
  const BasicExample({super.key});

  @override
  State<BasicExample> createState() => _BasicExampleState();
}

class _BasicExampleState extends State<BasicExample> {
  late final StreamSubscription<Object?> _subscription;
  int _received = 0;

  @override
  void initState() {
    super.initState();
    _subscription = Floaty.onData.listen((data) {
      if (mounted) setState(() => _received++);
    });
  }

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }

  Future<void> _show() async {
    await Floaty.showWith(
      const FloatyOptions(contentWidth: 300, contentHeight: 400),
    );
  }

  Future<void> _send() async {
    await Floaty.send('Hello overlay!');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Basic Chathead')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ElevatedButton(onPressed: _show, child: const Text('Show')),
            Text('Received from overlay: $_received'),
            ElevatedButton(
              onPressed: _send,
              child: const Text('Send to overlay'),
            ),
          ],
        ),
      ),
    );
  }
}

class OverlayContent extends StatelessWidget {
  const OverlayContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      child: Center(
        child: ElevatedButton(
          onPressed: () => FloatyOverlay.shareData('Hello main app!'),
          child: const Text('Send to app'),
        ),
      ),
    );
  }
}
```

## Checking the permission yourself

`Floaty.showWith` asks for the overlay permission on its own. To check
first, for example to explain why you need it, use the permission calls
on `Floaty`:

```dart
Future<void> showIfAllowed() async {
  if (!await Floaty.checkPermission()) {
    final granted = await Floaty.requestPermission();
    if (!granted) return;
  }
  await Floaty.showWith(const FloatyOptions(title: 'Chat'));
}
```

See the [full gallery app](https://github.com/crdzbird/floaty_chatheads/tree/main/floaty_chatheads/example)
for 20 runnable examples covering messenger chat, a mini player, map
sync, notification counters, several bubbles, survival after app death,
proxy streams and more. The mini player and notification counter demos
use the ready-made overlays of
[floaty_chatheads_widgets](https://pub.dev/packages/floaty_chatheads_widgets).
