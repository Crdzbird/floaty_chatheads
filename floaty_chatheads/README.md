# Floaty Chatheads

<p align="center"><img src="https://raw.githubusercontent.com/Crdzbird/floaty_chatheads/main/media/banner.png" alt="Floaty Chatheads: floating bubble overlays for Flutter on Android and iOS" /></p>

[![style: very good analysis][very_good_analysis_badge]][very_good_analysis_link]
[![License: MIT][license_badge]][license_link]

**Floating bubble overlays for Flutter, like Messenger chatheads, but for any widget.**

A chathead is a small round bubble that floats above your app (and, on
Android, above other apps). The user drags it around, it snaps to the
screen edges, and a tap expands it into a panel. With this plugin the
panel is any Flutter widget: a chat window, a mini player, quick actions,
a dashboard or a map. One Dart API drives both Android and iOS.

<table>
  <tr>
    <th>Show, drag, open, close</th>
    <th>Several bubbles</th>
    <th>Two-way state</th>
    <th>iOS</th>
  </tr>
  <tr>
    <td><img src="https://raw.githubusercontent.com/Crdzbird/floaty_chatheads/main/media/demo_basics.gif" width="200" alt="A bubble is shown, dragged to the edge, opened into a panel and dragged onto the close target" /></td>
    <td><img src="https://raw.githubusercontent.com/Crdzbird/floaty_chatheads/main/media/demo_multi.gif" width="200" alt="Three bubbles expand in a row and each opens its own panel" /></td>
    <td><img src="https://raw.githubusercontent.com/Crdzbird/floaty_chatheads/main/media/demo_player.gif" width="200" alt="A mini player panel and the app stay in sync while tracks change" /></td>
    <td><img src="https://raw.githubusercontent.com/Crdzbird/floaty_chatheads/main/media/demo_ios.gif" width="200" alt="On iOS the bubble snaps to the edge, opens a panel and exchanges messages with the app" /></td>
  </tr>
</table>

Every demo above is a page of the [example app](example/).

## How it works

Your app calls `Floaty.showWith`, and the plugin opens a bubble. The
overlay is a separate Flutter engine with its own `main()`-style entry
point, so it has its own widget tree and its own state. The two engines
talk over one message path: `Floaty.send` and `Floaty.onData` in the
app, `FloatyOverlay.shareData` and `FloatyOverlay.onData` in the
overlay. Dragging the bubble onto the close target (Android) or calling
`Floaty.close` dismisses it.

## Getting started, step by step

1. **Add the package.** Put `floaty_chatheads` in your `pubspec.yaml`
   (see [Install](#install)). There is no native setup to do.
2. **Write the overlay.** Add a top-level function marked
   `@pragma('vm:entry-point')` that calls `FloatyOverlayApp.run` with the
   widget to show in the panel. This is the bubble's own `main()`.
3. **Show the bubble.** Call `Floaty.showWith(const FloatyOptions(...))`
   from a button or any other event. On Android it asks for the overlay
   permission the first time and returns `false` if the user says no.
4. **Talk to it.** Send with `Floaty.send` and listen on `Floaty.onData`
   in the app. In the overlay, use `FloatyOverlay.shareData` and
   `FloatyOverlay.onData`. See [Sending data](#sending-data).
5. **Close it.** The user drags the bubble onto the close target
   (Android), or you call `Floaty.close()`. Listen on `Floaty.onClosed`
   to know when it is gone.

[Hello world](#hello-world) puts steps 1 to 3 in one file, and the
[Recipes](#recipes) build on it.

## Install

```yaml
dependencies:
  floaty_chatheads: ^4.1.0
  material_ui: ^1.13.0
```

Requirements: Flutter 3.47 or later, Dart 3.13, Android 7.0 (API 24),
iOS 15.0. Android builds use Flutter's built-in Kotlin (AGP 9 or later).

## Platform setup

There is nothing to add to your project. The native parts are merged
into your app automatically.

| Platform | What the plugin already provides |
|---|---|
| Android | The `SYSTEM_ALERT_WINDOW`, `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_SPECIAL_USE` and `POST_NOTIFICATIONS` permissions, the foreground service (with its Android 14 `specialUse` subtype), the notification channel, a default bubble icon, and the runtime prompts for the overlay permission and the Android 13 notification permission. |
| iOS | Nothing is required: no permissions, no `Info.plist` keys, no Podfile edits. Works with Swift Package Manager and CocoaPods. |

Two things are yours on Android:

- **Google Play declaration.** The foreground service uses the
  `specialUse` type, which Play Console asks you to justify when you
  publish (for example "floating chat bubble overlay").
- **`INTERNET` permission** if you use `IconSource.network` in release
  builds. The plugin does not add it for apps that never download icons.

Details: [Android guide](doc/android.md), [iOS guide](doc/ios.md).

## Hello world

The overlay needs a top-level function marked
`@pragma('vm:entry-point')`. `FloatyOverlayApp.run` initializes the
overlay engine, sets up messaging and runs your widget in a
`MaterialApp`. `Floaty.showWith` asks for the overlay permission when
needed (Android only) and shows the chathead.

```dart
import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const MaterialApp(home: Home()));

@pragma('vm:entry-point')
void overlayMain() => FloatyOverlayApp.run(
  const FloatySimplePanel(
    title: 'Hello',
    child: Text('I am a floating overlay!'),
  ),
  bubble: const FloatyBubble(label: 'Hello'),
);

Future<void> showChathead() async {
  final shown = await Floaty.showWith(
    const FloatyOptions(title: 'My chathead', size: ContentSizePreset.card),
  );
  if (!shown) {
    debugPrint('The user declined the overlay permission.');
  }
}

class Home extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(
    body: Center(
      child: ElevatedButton(
        onPressed: showChathead,
        child: Text('Show chathead'),
      ),
    ),
  );
}
```

That is the whole setup. A few things to know:

- `bubble:` is what iOS shows while the chathead is collapsed. On iOS the
  collapsed bubble is the overlay's own Flutter view at bubble size, so
  without it your panel would be squeezed into a small circle.
  `FloatyBubble` draws the first letter of its label. Android draws its
  bubble natively and ignores `bubble:`. `FloatySimplePanel` already
  switches to a bubble on its own; `bubble:` matters most for your own
  panel widgets. See the [iOS guide](doc/ios.md).
- `Floaty.showWith` returns once the overlay is listening, so data you
  send right after it arrives. If the overlay does not start within
  `readyTimeout` (10 seconds), the plugin closes it and throws
  `FloatyOverlayNotReadyException`. The usual causes are a misspelled
  entry point, a missing `@pragma('vm:entry-point')`, or an entry point
  outside `main.dart` without `entryPointLibrary`.
- `FloatyOptions` is a `const` value. Keep one per kind of chathead and
  use `copyWith` for variations. Every field is listed in
  [doc/options.md](doc/options.md).

### Entry point in another file

By default the engine looks for the entry point in your app's root
library (the file with `main()`). To keep it elsewhere, name its library:

```dart
Future<void> showFromOverlayFile() async {
  await Floaty.showWith(
    const FloatyOptions(entryPointLibrary: 'package:my_app/overlay.dart'),
  );
}
```

### Sending data

The main app sends with `Floaty.send` and listens on `Floaty.onData`:

```dart
Future<void> talkToOverlay() async {
  Floaty.onData.listen((data) => debugPrint('Overlay said: $data'));
  await Floaty.send({'message': 'Hello overlay!'});
}
```

The overlay does the same with `FloatyOverlay`:

```dart
Future<void> talkToApp() async {
  FloatyOverlay.onData.listen((data) => debugPrint('App said: $data'));
  await FloatyOverlay.shareData({'action': 'button_pressed'});
}
```

Values travel with `StandardMessageCodec`: numbers, strings, lists,
maps and `Uint8List` arrive as sent. For typed actions, shared state and
request/response calls, use the Kits described in
[doc/messaging.md](doc/messaging.md).

## Recipes

Each recipe is a complete snippet against the current API. The
[example app](example/) has a runnable demo for each.

### A branded chathead with a badge

An avatar as the bubble, your colors, a pop-in entrance, a bubble that
snaps to the right edge and remembers where it was left, and an unread
count:

```dart
final support = FloatyOptions(
  entryPoint: 'supportOverlay',
  title: 'Support',
  size: ContentSizePreset.halfScreen,
  entranceAnimation: EntranceAnimation.pop,
  snap: const SnapConfig(edge: SnapEdge.right, margin: 8, persistPosition: true),
  icon: const FloatyIconOptions(widget: CircleAvatar(child: Text('S'))),
  theme: ChatHeadTheme(
    badgeColor: Colors.teal.toARGB32(),
    bubbleBorderColor: Colors.white.toARGB32(),
    bubbleBorderWidth: 2,
  ),
);

Future<void> openSupport(int unread) async {
  if (!await Floaty.showWith(support)) return;
  await Floaty.updateBadge(unread);
  Floaty.onClosed.listen((id) => debugPrint('Closed $id'));
}
```

`Floaty.expand()` and `Floaty.collapse()` open and close the panel
from code, for example when a new message arrives.

### The overlay panel

The entry point named in `entryPoint`, with a panel that talks back to
the app and closes itself:

```dart
@pragma('vm:entry-point')
void supportOverlay() => FloatyOverlayApp.run(
  const SupportPanel(),
  bubble: const FloatyBubble(label: 'Support', color: Colors.teal),
);

class SupportPanel extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => FloatySimplePanel(
    title: 'Support',
    child: Column(
      children: [
        const Text('How can we help?'),
        TextButton(
          onPressed: () => FloatyOverlay.shareData({'action': 'call_me'}),
          child: const Text('Call me back'),
        ),
        TextButton(
          onPressed: FloatyOverlay.closeOverlay,
          child: const Text('Close'),
        ),
      ],
    ),
  );
}
```

### TalkBack and VoiceOver in your language

Every word a screen reader says about the chathead can be replaced.
Fields you leave out keep the built-in English text, and `{count}` is
replaced with the badge number:

<!-- cspell:disable -->

```dart
const spanish = FloatyOptions(
  semantics: ChatHeadSemantics(
    label: 'Chat de soporte',
    hint: 'Toca dos veces para abrir la conversacion',
    badge: '{count} mensajes sin leer',
    expandAction: 'Abrir chat',
    collapseAction: 'Minimizar chat',
    closeAction: 'Cerrar chat',
    expandedAnnouncement: 'Chat abierto',
    collapsedAnnouncement: 'Chat minimizado',
  ),
);
```

<!-- cspell:enable -->

All 13 fields and what each platform reads are in
[doc/theming.md](doc/theming.md#custom-spoken-text).

### Several bubbles (Android)

Extra bubbles stack behind the first and open as a Messenger-style row.
Give each one a label so TalkBack can tell them apart:

```dart
Future<void> showContacts() async {
  await Floaty.showWith(const FloatyOptions(title: 'Messages'));
  await Floaty.addChatHead(
    id: 'ana',
    iconWidget: const CircleAvatar(child: Text('A')),
    label: 'Chat with Ana',
  );
  await Floaty.addChatHead(
    id: 'ben',
    iconWidget: const CircleAvatar(child: Text('B')),
    label: 'Chat with Ben',
  );
}
```

### A chathead when the user leaves (Android)

The chathead shows when the app goes to the background, hides when it
comes back, and stays after the app is killed. With
`stayReadyInForeground` it also shows when the app is swiped away from
Recents, at the cost of a notification while the app is open:

```dart
Future<void> showWhenLeaving() async {
  await Floaty.showWith(
    const FloatyOptions(
      autoLaunchOnBackground: true,
      persistOnAppClose: true,
      stayReadyInForeground: true,
    ),
  );
}
```

### Tie the chathead to a screen

`FloatyController` tracks whether the chathead is showing, closes it
when the screen goes away and rebuilds a `ListenableBuilder` on change:

```dart
class ChatButton extends StatefulWidget {
  const new({super.key});

  @override
  State<ChatButton> createState() => _ChatButtonState();
}

class _ChatButtonState extends State<ChatButton> {
  late final controller = FloatyController(
    options: const FloatyOptions(title: 'Chat'),
    onData: (data) => debugPrint('Overlay said: $data'),
  );

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) => FilledButton(
      onPressed: controller.toggle,
      child: Text(controller.isActive ? 'Close chat' : 'Open chat'),
    ),
  );
}
```

For typed actions, shared state and calls between the two engines, see
the Kits in [doc/messaging.md](doc/messaging.md#the-kits).

## Which API do I need?

| I want to | Use | Guide |
|---|---|---|
| Show, toggle or close the chathead | `Floaty.showWith`, `Floaty.toggleWith`, `Floaty.close` with a `FloatyOptions` | [Options](doc/options.md) |
| Tie the chathead to a screen | `FloatyController(options: ...)` with a `ListenableBuilder` | [Options](doc/options.md#floatycontroller) |
| Check or request the overlay permission yourself | `Floaty.ensurePermission`, `Floaty.checkPermission`, `Floaty.requestPermission` | [Android](doc/android.md#permissions) |
| Show UI only once the overlay permission is granted | `FloatyPermissionGate` | [Android](doc/android.md#permissions) |
| Build the overlay UI | `FloatyOverlayApp.run`, `FloatySimplePanel`, `FloatyBubble` | [Overlay](doc/overlay.md) |
| Rebuild overlay widgets on overlay events | `FloatyOverlayApp.runScoped` and `FloatyScope.of` | [Overlay](doc/overlay.md#floatyscope) |
| Send raw data either way | `Floaty.send` / `Floaty.onData`, `FloatyOverlay.shareData` / `FloatyOverlay.onData` | [Messaging](doc/messaging.md) |
| Typed actions, shared state and RPC | `FloatyHostKit`, `FloatyOverlayKit`, `FloatyOverlayScope` | [Messaging](doc/messaging.md#the-kits) |
| Stream high-frequency data to the overlay | `FloatyProxyStream` with a `StreamKey` | [Messaging](doc/messaging.md#proxy-streams) |
| Use a widget or an animation as the bubble icon | `FloatyIconOptions`, `Floaty.updateIcon`, `Floaty.startIconAnimation` | [Options](doc/options.md#icons) |
| Show several bubbles (Android) | `Floaty.addChatHead`, `Floaty.removeChatHead` | [Options](doc/options.md#several-bubbles) |
| Colors of the bubble and the overlay | `ChatHeadTheme`, `FloatyOverlay.palette` | [Theming](doc/theming.md) |
| Keep the overlay after the app is killed (Android) | `persistOnAppClose` | [Android](doc/android.md#overlay-survival) |
| Show the chathead when the app is swiped away from the foreground (Android) | `stayReadyInForeground` | [Android](doc/android.md#stay-ready-in-the-foreground) |
| A ready-made mini player or notification card | `FloatyMiniPlayer`, `FloatyNotificationCard` | [floaty_chatheads_widgets](https://pub.dev/packages/floaty_chatheads_widgets) |
| Unit test code that uses the plugin | `package:floaty_chatheads/testing.dart` | [Testing](doc/testing.md) |

The low-level primitives behind the Kits (`FloatyActionRouter`,
`FloatyStateChannel`, `FloatyProxyHost`, `FloatyProxyClient`) and the
offscreen renderer `FloatyWidgetRenderer` live in
`package:floaty_chatheads/advanced.dart`. Most apps never need them.

## Platform comparison

The Dart API is the same on both platforms; the native implementations
differ because of what each OS allows.

| Capability | Android | iOS |
|---|---|---|
| **Overlay scope** | System-wide, above all apps | Above your app only |
| **Permissions** | `SYSTEM_ALERT_WINDOW`, requested for you | None; `checkPermission` and `requestPermission` return `true` |
| **Collapsed bubble** | Native view with a bitmap icon | The overlay's Flutter view (`bubble:` / `FloatyBubble`) |
| **Widget and animated icons** | Yes (`FloatyIconOptions`) | Not used; draw the bubble in Flutter instead |
| **Dragging and edge snapping** | Spring physics, configurable edge and margin | Spring physics, configurable edge and margin |
| **Close** | Drag to the close target, or from Dart | From Dart (`Floaty.close`, `FloatyOverlay.closeOverlay`) |
| **Entrance animations** | Pop, slide from edge, fade | Pop, slide from edge, fade |
| **Badge counter** | Native badge | Native badge |
| **Expand and collapse from Dart** | Yes | Yes |
| **Theming** | Badge, border, shadow, close tint, palette | Badge, border, shadow, palette |
| **Size presets** | `compact`, `card`, `halfScreen`, `fullScreen` | `compact`, `card`, `halfScreen`, `fullScreen` |
| **Position persistence** | Yes | Yes (`UserDefaults`) |
| **Rotation and resizes** | Bubble re-snaps, panel re-laid out and shrunk to fit | Same on iOS 16 and later, inside the safe area |
| **Back while expanded** | Pops overlay routes, then collapses (predictive back on API 33 and later) | Not applicable |
| **Foreground service** | Keeps the overlay across app switches | Not applicable (app-level window) |
| **Overlay survival** | Survives app death with `persistOnAppClose` | Not applicable |
| **Several bubbles** | Messenger-style row | One bubble; `addChatHead` and `removeChatHead` do nothing |
| **Messaging, Kits, proxy streams** | Yes | Yes |
| **Debug inspector** | FPS, spring HUD, bounds, message log | `getDebugInfo()` and console logs |
| **Accessibility** | TalkBack labels, actions and announcements, all configurable with `FloatyOptions.semantics` | VoiceOver bubble label, hint, badge value, actions and panel contents, configurable with `FloatyOptions.semantics` |
| **Minimum version** | Android 7.0 (API 24) | iOS 15.0 |

## Examples

The [example app](example/) has 20 demos behind a gallery page: basic
show and send, Messenger-style chat, a mini player, click-through quick
actions, a badge counter, a timer with live resizing, several bubbles, a
full-screen dashboard, theming, TalkBack, an interactive map with the
Kits, overlay survival, GPS and sensor proxy streams, auto launch,
widget icons and a panel anchor playground.
[`example/lib/quickstart.dart`](example/lib/quickstart.dart) is a
minimal integration you can copy.

```bash
cd floaty_chatheads/example
flutter run
```

## More

- [Options](doc/options.md): every `FloatyOptions` field, sizes, snapping,
  icons, notification, faster shows, `FloatyController`.
- [Overlay](doc/overlay.md): `FloatyOverlayApp`, `FloatySimplePanel`,
  `FloatyBubble`, `FloatyScope` and the `FloatyOverlay` API.
- [Messaging](doc/messaging.md): `send` and `onData`, the Kits, actions,
  state, RPC, proxy streams and connection tracking.
- [Theming and accessibility](doc/theming.md): `ChatHeadTheme` colors
  and custom TalkBack and VoiceOver text with `ChatHeadSemantics`.
- [Android](doc/android.md): permissions, foreground service, survival,
  auto launch and staying ready in the foreground, Back, rotation and the
  debug inspector.
- [iOS](doc/ios.md): window and scene behavior, the collapsed bubble and
  the limits of an in-app overlay.
- [Testing](doc/testing.md): fakes for unit tests and the plugin's own
  test commands.
- [Migration](doc/migration.md): upgrading from 3.x to 4.0, moving to
  `FloatyOptions` in 3.3.0, and older upgrades.
- [Benchmarks](doc/benchmarks.md): show, message and expand latency per
  release.
- [Changelog](CHANGELOG.md).

## Acknowledgements

- [flutter_overlay_window](https://pub.dev/packages/flutter_overlay_window)
  by Saad Farhan inspired the approach to hosting Flutter widgets in
  system overlay windows.
- [Facebook Rebound](https://github.com/facebookarchive/rebound): the
  Android bubble springs keep Rebound's Origami tension, friction,
  bounciness and speed tuning. The plugin used the library until 3.2.0
  and now runs its own small spring solver with the same tuning.
- [Very Good CLI](https://github.com/VeryGoodOpenSource/very_good_cli)
  generated the project scaffolding and federated plugin structure.

## License

MIT. See [LICENSE](LICENSE).

[license_badge]: https://img.shields.io/badge/license-MIT-blue.svg
[license_link]: https://opensource.org/licenses/MIT
[very_good_analysis_badge]: https://img.shields.io/badge/style-very_good_analysis-B22C89.svg
[very_good_analysis_link]: https://pub.dev/packages/very_good_analysis
