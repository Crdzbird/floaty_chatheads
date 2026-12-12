# Floaty Chatheads

<p align="center"><img src="media/banner.png" alt="Floaty Chatheads: floating bubble overlays for Flutter on Android and iOS" /></p>

[![style: very good analysis][very_good_analysis_badge]][very_good_analysis_link]
[![License: MIT][license_badge]][license_link]

Floating chathead bubbles for Flutter on Android and iOS. A draggable
bubble snaps to the screen edges and expands into any Flutter widget,
running in its own engine and talking to your app over typed messages.
On Android the bubble floats above other apps and can outlive your app.

<table>
  <tr>
    <th>Show, drag, open, close</th>
    <th>Several bubbles</th>
    <th>Two-way state</th>
    <th>iOS</th>
  </tr>
  <tr>
    <td><img src="media/demo_basics.gif" width="200" alt="A bubble is shown, dragged to the edge, opened into a panel and dragged onto the close target" /></td>
    <td><img src="media/demo_multi.gif" width="200" alt="Three bubbles expand in a row and each opens its own panel" /></td>
    <td><img src="media/demo_player.gif" width="200" alt="A mini player panel and the app stay in sync while tracks change" /></td>
    <td><img src="media/demo_ios.gif" width="200" alt="On iOS the bubble snaps to the edge, opens a panel and exchanges messages with the app" /></td>
  </tr>
</table>

Every demo is a page of the [example app](floaty_chatheads/example/).

## What you can build

- A support or chat bubble with your avatar, colors and an unread badge.
- A mini player, timer or quick actions panel that stays on screen while
  the user moves around (on Android, even over other apps).
- Several bubbles at once that expand in a row, Messenger style.
- A chathead that appears when the user leaves the app and survives the
  app being closed (Android).

## What's new in 4.1.0

- `FloatyOptions.semantics` sets the text TalkBack and VoiceOver read for
  the chathead, so you can translate it or match your app's wording.
- `Floaty.addChatHead(id, label: ...)` gives each bubble its own spoken
  label.
- On Android, TalkBack can now reach the collapsed bubble, and its
  expand, collapse and close actions work.
- `FloatyOptions.stayReadyInForeground` keeps an auto-launch chathead
  ready while the app is open, so it appears at once when the user
  leaves (Android).

Every change is in the [changelog](floaty_chatheads/CHANGELOG.md).

## Packages

This is a federated plugin. Apps depend only on `floaty_chatheads`;
Flutter adds the right platform package. `floaty_chatheads_widgets` is
an optional extra.

| Package | Description |
|---|---|
| [`floaty_chatheads`](floaty_chatheads/) | The app-facing API. This is what you depend on. |
| [`floaty_chatheads_platform_interface`](floaty_chatheads_platform_interface/) | The platform contract and shared models. |
| [`floaty_chatheads_android`](floaty_chatheads_android/) | Android implementation in Kotlin with Pigeon. |
| [`floaty_chatheads_ios`](floaty_chatheads_ios/) | iOS implementation in Swift with Pigeon. |
| [`floaty_chatheads_widgets`](floaty_chatheads_widgets/) | Optional ready-made overlays: a mini player and a notification card. |

## Getting started

1. **Add the package.** Put `floaty_chatheads: ^4.1.0` and
   `material_ui: ^1.13.0` in your dependencies (Flutter 3.47 or later,
   Dart 3.13). There is no manifest, `Info.plist` or Podfile change.
2. **Write the overlay.** Add a top-level function marked
   `@pragma('vm:entry-point')` that calls `FloatyOverlayApp.run` with the
   widget to show in the panel. It is the bubble's own `main()`.
3. **Show the bubble.** Call `Floaty.showWith(const FloatyOptions(...))`.
   On Android it asks for the overlay permission the first time and
   returns `false` if the user says no.
4. **Talk to it.** `Floaty.send` and `Floaty.onData` in the app,
   `FloatyOverlay.shareData` and `FloatyOverlay.onData` in the overlay.
5. **Close it.** The user drags the bubble onto the close target
   (Android), or you call `Floaty.close()`.

All five steps in one file:

```dart
import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const MaterialApp(home: Home()));

@pragma('vm:entry-point')
void overlayMain() => FloatyOverlayApp.run(
  FloatySimplePanel(
    title: 'Hello',
    child: TextButton(
      onPressed: () => FloatyOverlay.shareData({'tapped': true}),
      child: const Text('Say hi to the app'),
    ),
  ),
  bubble: const FloatyBubble(label: 'Hello'),
);

Future<void> showChathead() async {
  final shown = await Floaty.showWith(const FloatyOptions(title: 'Hello'));
  if (!shown) {
    return;
  }
  Floaty.onData.listen((data) => debugPrint('Overlay said: $data'));
  await Floaty.send({'greeting': 'Hi from the app'});
}

class Home extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(
    body: Center(
      child: Wrap(
        spacing: 8,
        children: [
          ElevatedButton(onPressed: showChathead, child: Text('Show')),
          OutlinedButton(onPressed: Floaty.close, child: Text('Close')),
        ],
      ),
    ),
  );
}
```

The [package README](floaty_chatheads/README.md) explains each step and
has [recipes](floaty_chatheads/README.md#recipes) for a branded bubble
with a badge, screen reader text in your language, several bubbles, a
chathead that shows when the user leaves the app, and a chathead tied to
one screen.

## Documentation

Start with the [package README](floaty_chatheads/README.md), then the
guides: [options](floaty_chatheads/doc/options.md),
[overlay](floaty_chatheads/doc/overlay.md),
[messaging](floaty_chatheads/doc/messaging.md),
[theming](floaty_chatheads/doc/theming.md),
[Android](floaty_chatheads/doc/android.md), [iOS](floaty_chatheads/doc/ios.md),
[testing](floaty_chatheads/doc/testing.md),
[migration](floaty_chatheads/doc/migration.md) and
[benchmarks](floaty_chatheads/doc/benchmarks.md). The
[example app](floaty_chatheads/example/) has 20 demos, and the
[changelog](floaty_chatheads/CHANGELOG.md) lists every release.

## License

MIT. See [LICENSE](LICENSE).

[license_badge]: https://img.shields.io/badge/license-MIT-blue.svg
[license_link]: https://opensource.org/licenses/MIT
[very_good_analysis_badge]: https://img.shields.io/badge/style-very_good_analysis-B22C89.svg
[very_good_analysis_link]: https://pub.dev/packages/very_good_analysis
