# Floaty Chatheads Android Example

This package is the Android implementation of
[floaty_chatheads](https://pub.dev/packages/floaty_chatheads).
It is not intended for direct use. Add `floaty_chatheads` to your
`pubspec.yaml` instead.

```dart
import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const MaterialApp(home: BasicExample()));

@pragma('vm:entry-point')
void overlayMain() => FloatyOverlayApp.run(
  const OverlayContent(),
  bubble: const FloatyBubble(label: 'Hello'),
);

Future<void> showChathead() async {
  await Floaty.showWith(
    const FloatyOptions(contentWidth: 300, contentHeight: 400),
  );
}

class BasicExample extends StatelessWidget {
  const BasicExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: ElevatedButton(
          onPressed: showChathead,
          child: Text('Show Chathead'),
        ),
      ),
    );
  }
}

class OverlayContent extends StatelessWidget {
  const OverlayContent({super.key});

  @override
  Widget build(BuildContext context) {
    return const Material(child: Center(child: Text('Hello from overlay!')));
  }
}
```

See the [full gallery app](https://github.com/crdzbird/floaty_chatheads/tree/main/floaty_chatheads/example)
for complete examples.
