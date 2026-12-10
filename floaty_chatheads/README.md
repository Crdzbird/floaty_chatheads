# Floaty Chatheads

[![style: very good analysis][very_good_analysis_badge]][very_good_analysis_link]
[![License: MIT][license_badge]][license_link]
[![coverage: 100%][coverage_badge]][coverage_link]
[![tests: 300 passed][tests_badge]][tests_link]

**Floating bubble overlays for Flutter, like Facebook Messenger chatheads, but for any widget.**

Ever used Facebook Messenger on Android and seen that little circular bubble
floating on top of everything? That is a "chathead." This plugin lets you build
the same thing in Flutter: a draggable bubble that floats above your app (or
even above *other* apps on Android) and expands into any Flutter widget you want:
a mini player, a chat window, quick-action buttons, a dashboard, or anything
else you can dream up.

<table>
  <tr>
    <th>Android</th>
    <th>Android</th>
    <th>iOS</th>
  </tr>
  <tr>
    <td>
      <img src="https://raw.githubusercontent.com/Crdzbird/floaty_chatheads/main/media/feat1_demo.gif" width="300" alt="Android demo 1" />
    </td>
    <td>
      <img src="https://raw.githubusercontent.com/Crdzbird/floaty_chatheads/main/media/feat2_demo.gif" width="300" alt="Android demo 2" />
    </td>
    <td>
      <img src="https://raw.githubusercontent.com/Crdzbird/floaty_chatheads/main/media/ios_demo.gif" width="300" alt="iOS demo" />
    </td>
  </tr>
</table>

---

## Why Floaty Chatheads?

| What you get | Why it matters |
|---|---|
| **One API, two platforms** | Write your overlay once and it works on Android *and* iOS with the same Dart code |
| **Any Flutter widget** | The expanded panel is a full Flutter engine, so you can use any widget, package, or animation |
| **Spring-physics drag** | The bubble snaps to screen edges with smooth, natural-feeling spring animations |
| **Survives app death (Android)** | Your overlay stays alive even if the user kills the main app |
| **Widget-based icons** | Use any Flutter widget as the chathead bubble or close target, with no image assets required |
| **Animated icons** | Drive icon animations from Dart at configurable FPS with a simple builder callback |
| **Zero-boilerplate helpers** | Show a chathead in 3 lines; build an overlay widget in 1 line |
| **Built-in messaging** | Send data back and forth between your main app and the overlay in real time |
| **Theming & accessibility** | Full TalkBack / VoiceOver support, customizable colors, and a debug inspector |
| **Production-ready** | 300+ tests, 100% coverage on handwritten code, MIT licensed |

---

## How It Works (the big picture)

```
 Your Main App                              Floating Overlay
 -------------                              ----------------
 +------------------+                       +------------+
 |                  |   showChatHead()      |   Bubble   |  draggable, snaps
 |  FloatyChatheads +---------------------->|   (icon)   |  to screen edges
 |                  |                       +-----+------+
 |  shareData({})   |<--- bidirectional --->      |
 |  onData.listen() |     messaging               | tap
 |                  |                             v
 |                  |                       +------------+
 +------------------+                       |  Content   |  any Flutter widget
                                            |  Panel     |  you define
                                            +------------+
```

1. **You call `showChatHead()`** from your main app. This launches a floating
   bubble on the screen.
2. **The bubble is draggable.** Users can drag it around; it snaps to screen
   edges with spring physics.
3. **Tapping the bubble expands a content panel.** This is a completely
   separate Flutter widget running in its own engine (think of it as a
   mini-app inside the overlay).
4. **Your main app and the overlay can talk to each other** using
   `shareData()` / `onData` streams, or the higher-level helpers like
   `FloatyStateChannel`, `FloatyActionRouter`, and `FloatyProxyClient`.
5. **Dragging the bubble to the close target** (bottom of the screen) dismisses
   the overlay.

> **Key concept, separate engine:** The overlay runs in its own Flutter
> engine, not inside your app's widget tree. This means it has its own
> `main()` function (called an "entry point") and its own state. The plugin
> handles all the wiring between the two engines for you.

---

## Hello World (30 seconds)

The shortest possible setup. No icon assets, no permission boilerplate,
no `ChatHeadConfig`, just a top-level entry point and one method call:

```dart
import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const MaterialApp(home: Home()));

// 1. Top-level overlay entry point (runs in its own Flutter engine).
@pragma('vm:entry-point')
void overlayMain() => FloatyOverlayApp.run(
  const FloatySimplePanel(
    title: 'Hello',
    child: Text('I am a floating overlay!'),
  ),
);

// 2. In your app: one call to show.
class Home extends StatelessWidget {
  const Home({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: ElevatedButton(
        onPressed: () => Floaty.show(title: 'My Chathead'),
        child: const Text('Show Chathead'),
      ),
    ),
  );
}
```

That's the entire setup. The plugin ships a built-in bubble icon for
Android, asks for the overlay permission automatically (also Android
only), and gives the overlay a styled card with a close button. On
iOS no permissions are needed at all.

**Three names to remember:**

- **`Floaty.show()`**: handles permission + shows the chathead, with
  every option as a named parameter.
- **`FloatyOverlayApp.run(child)`**: bootstraps the overlay isolate.
- **`FloatySimplePanel`**: pre-built styled card for overlay content.
  On iOS the collapsed bubble is your overlay widget at bubble size, so
  below 120 points the panel draws a round bubble with the first letter
  of its title instead of the card.

Want to customize icons, theming, snap behavior, or wire up two-way
messaging? Keep reading. Everything you just saw is the same
`Floaty` / `FloatyChatheads` API underneath, just with the noisy
parameters defaulted.

---

## Quick Start (5 minutes)

### 1. Install

```yaml
dependencies:
  floaty_chatheads: ^3.1.0
  material_ui: ^1.13.0
```

```bash
flutter pub get
```

**Requirements:** Flutter `>=3.47.0` / Dart `^3.13.0`, Android 7.0+
(API 24), iOS 15.0+. Android builds use Flutter's built-in Kotlin
(AGP 9+); no Kotlin Gradle Plugin is applied by this plugin. If you are
upgrading from 2.x, see the [3.0 migration notes](#migrating-from-2x-to-30).

### 2. Platform setup

Nothing to add. Everything native is bundled and merged into your app automatically:

| Platform | What the plugin already provides |
|---|---|
| Android | `SYSTEM_ALERT_WINDOW`, `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_SPECIAL_USE` and `POST_NOTIFICATIONS` permissions, the foreground service declaration (with its Android 14 `specialUse` subtype), the notification channel, a default bubble icon, and the runtime permission prompts (overlay permission, and the Android 13+ notification permission). |
| iOS | Nothing is required: no permissions, no `Info.plist` keys, no Podfile edits. Works with Swift Package Manager (default) and CocoaPods. |

The only thing you own is a **Google Play declaration**: the foreground
service uses the `specialUse` type, which Play Console asks you to
justify when you publish ("floating chat bubble overlay").

> Using `IconSource.network` in release builds? Add the `INTERNET`
> permission to your own manifest; the plugin does not force it on apps
> that never download icons.

### 3. Create the overlay widget

The overlay runs in its own Flutter engine, so it needs a **top-level
function** marked with `@pragma('vm:entry-point')`. `FloatyOverlayApp.run()`
takes care of `WidgetsFlutterBinding`, wraps your widget in a `MaterialApp`,
and calls `FloatyOverlay.setUp()` so messaging works out of the box:

```dart
@pragma('vm:entry-point')
void overlayMain() => FloatyOverlayApp.run(
  const FloatySimplePanel(
    title: 'Hello',
    child: Text('Hello from the overlay!'),
  ),
);
```

Put it in `main.dart` and you are done. To keep it in **another file**,
tell the plugin which library defines it:

```dart
// lib/overlay.dart holds overlayMain()
await Floaty.show(entryPointLibrary: 'package:my_app/overlay.dart');
```

Without `entryPointLibrary` the engine only looks in your app's root
library (the file with `main()`).

`Floaty.show()` returns once the overlay is listening, so anything you
send right after it arrives. If the overlay does not start within
`readyTimeout` (10 seconds by default), the plugin closes it and throws
`FloatyOverlayNotReadyException`. The usual causes are a misspelled
entry point, a function outside `main.dart` without `entryPointLibrary`,
a missing `@pragma('vm:entry-point')` (release builds tree-shake the
function), or an entry point that never calls `FloatyOverlay.setUp()`.
`FloatyOverlayApp.run` calls it for you.

### 4. Show the chathead

```dart
import 'package:floaty_chatheads/floaty_chatheads.dart';

Future<void> launchChatHead() async {
  // Checks the overlay permission, asks for it if needed, then shows.
  final shown = await Floaty.show(
    title: 'My Chathead',               // foreground notification title
    size: ContentSizePreset.card,       // or contentWidth: / contentHeight:
    panelAnchor: PanelAnchor.below,     // below (default) / above / auto
    snap: const SnapConfig(edge: SnapEdge.right, persistPosition: true),
    theme: const ChatHeadTheme(badgeColor: 0xFFE91E63),
    persistOnAppClose: true,            // survive app death (Android)
  );
  if (!shown) {
    // The user declined the overlay permission (Android only).
  }
}
```

Every option of `FloatyChatheads.showChatHead` is available on
`Floaty.show`; see [Configuration Options](#configuration-options).
Need to skip the permission flow and drive it yourself? Call
`FloatyChatheads.showChatHead` directly.

### Widget-based icons (no image assets needed)

Use any Flutter widget as the chathead icon instead of an image:

```dart
await FloatyChatheads.showChatHead(
  entryPoint: 'overlayMain',
  iconWidget: const CircleAvatar(
    backgroundColor: Colors.indigo,
    child: Text('JD', style: TextStyle(color: Colors.white)),
  ),
);
```

For animated icons, pass a builder and enable animation:

```dart
await FloatyChatheads.showChatHead(
  entryPoint: 'overlayMain',
  iconBuilder: (v) => Transform.rotate(
    angle: v * 2 * 3.14159,
    child: const Icon(Icons.sync, color: Colors.white, size: 50),
  ),
  animateIcon: true,
  iconAnimationFps: 24,
);
```

The close target can also be a widget:

```dart
await FloatyChatheads.showChatHead(
  entryPoint: 'overlayMain',
  iconWidget: myBubbleWidget,
  closeIconWidget: Container(
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: LinearGradient(colors: [Colors.red, Colors.orange]),
    ),
    child: const Center(
      child: Icon(Icons.delete_outline, color: Colors.white, size: 32),
    ),
  ),
  closeBackgroundWidget: Container(
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white24, width: 2),
      color: Colors.black26,
    ),
  ),
);
```

Control animation at any time:

```dart
FloatyChatheads.stopIconAnimation();  // pause
FloatyChatheads.startIconAnimation(); // resume
FloatyChatheads.isIconAnimating;      // check state
```

### 5. Send data between app and overlay

```dart
// In your main app, send data to the overlay:
FloatyChatheads.shareData({'message': 'Hello overlay!'});

// In your main app, listen for data from the overlay:
FloatyChatheads.onData.listen((data) {
  print('Overlay said: $data');
});
```

```dart
// In the overlay widget, send data to the main app:
FloatyOverlay.shareData({'action': 'button_pressed'});

// In the overlay widget, listen for data from the main app:
FloatyOverlay.onData.listen((data) {
  print('Main app said: $data');
});
```

---

## Choose Your Level

Floaty Chatheads is designed so you can start simple and add complexity only
when you need it. Here is a roadmap:

| Level | What to use | Good for |
|---|---|---|
| **Beginner** | `Floaty.show()` + `Floaty.send()` / `Floaty.onData` | Simple overlays, quick prototypes |
| **Intermediate** | `FloatyOverlayApp.run()`, `FloatyScope`, `FloatyController` | Less boilerplate, lifecycle management |
| **Advanced** | `FloatyStateChannel`, `FloatyActionRouter`, `FloatyProxyHost/Client`, `FloatyHostKit` | Complex state sync, RPC, offline queueing |

All levels use the same underlying plugin; the helpers just reduce boilerplate.

---

## Faster Shows

Three opt-in options cut the time to a visible, responsive chathead:

```dart
// Start the overlay engine early, for example when the screen that can
// show the chathead opens. The next show with this entry point skips
// engine startup.
await Floaty.prewarm();

await Floaty.show(
  // Keep the engine for 30 s after close, so showing again is instant.
  keepEngineWarm: const Duration(seconds: 30),
  iconBuilder: (t) => Transform.rotate(
    angle: t * 6.28,
    child: const Icon(Icons.sync),
  ),
  animateIcon: true,
  // Render one cycle once and let native code repeat it, so no frames
  // cross the channel while it spins. Use it when the icon depends only
  // on `t`.
  iconAnimationLoop: true,
);
```

`showChatHead` also prewarms on its own while widget icons render, and
returns as soon as the overlay announces it is listening.

Messages between the app and the overlay use `StandardMessageCodec` and
are forwarded natively as raw bytes. Besides being faster, this means
doubles stay doubles (`2.0` no longer arrives as `2`) and `Uint8List`
values can be sent directly. Maps with `String` keys still arrive as
`Map<String, dynamic>`.

## Platform Comparison

The plugin exposes a **single Dart API** for both platforms, but the underlying
implementations differ due to OS-level constraints:

| Capability | Android | iOS |
|---|---|---|
| **Overlay scope** | System-wide (above all apps) | App-level (above your app only) |
| **Permissions** | `SYSTEM_ALERT_WINDOW` required | None required |
| **Bubble rendering** | Native `View` with bitmap icon | Flutter widget |
| **Edge snapping** | Spring physics with configurable margin | Spring physics with configurable margin |
| **Entrance animations** | Pop, slide, fade | Pop, slide, fade |
| **Badge counter** | Native drawn badge | Native drawn badge |
| **Theming** | Badge, border, shadow, close tint, palette | Badge, border, shadow, palette |
| **Size presets** | `compact`, `card`, `halfScreen`, `fullScreen` | `compact`, `card`, `halfScreen`, `fullScreen` |
| **Debug inspector** | FPS, spring HUD, bounds, message log | `getDebugInfo()` |
| **Accessibility** | Full TalkBack support | VoiceOver bubble label, badge value and panel contents |
| **Dragging** | Spring physics touch handler | `UIPanGestureRecognizer` |
| **Position persistence** | Supported | Supported (`UserDefaults`) |
| **Rotation and resizes** | Bubble re-snaps, panel re-laid out and shrunk to fit | Same on iOS 16+, inside the safe area |
| **Back while expanded** | Pops overlay routes, then collapses (predictive back on API 33+) | N/A |
| **Foreground service** | Persists across app switches | N/A (app-level window) |
| **Overlay survival** | Survives app death (service-owned engine) | N/A |
| **Bidirectional messaging** | Yes | Yes |
| **Multi-bubble** | Messenger-style row | Via Flutter API callback |
| **State channel** | `FloatyStateChannel<T>` bidirectional sync | `FloatyStateChannel<T>` bidirectional sync |
| **Action routing** | `FloatyActionRouter` with offline queueing | `FloatyActionRouter` (no queueing) |
| **Proxy RPC** | `FloatyProxyHost` / `FloatyProxyClient` | `FloatyProxyHost` / `FloatyProxyClient` |
| **Min platform version** | Android 7.0+ (API 24) | iOS 15.0+ |

> **Note:** On iOS, `checkPermission()` and `requestPermission()` always return
> `true` since no special permission is needed.

---

## Features at a Glance

| Category | What it does |
|---|---|
| **Chathead Bubbles** | Draggable bubble with spring-based edge snapping, entrance animations (pop, slide, fade), and multi-bubble support (Messenger-style row) |
| **Content Panel** | Any Flutter widget rendered in a separate engine, like a mini-app inside the overlay |
| **Bidirectional Messaging** | `shareData` / `onData` streams for real-time two-way communication |
| **Badge Counter** | Numeric badge on the bubble, updatable from either side |
| **Theming** | Badge colors, bubble border, shadow, close-target tint, and a full color palette forwarded to the overlay |
| **Size Presets** | Named sizes (`compact`, `card`, `halfScreen`, `fullScreen`) instead of raw pixel values |
| **Debug Inspector** | Native overlay with FPS counter, spring HUD, view bounds, and Pigeon message log (Android) |
| **Optional Logging** | All native logcat output is silent by default; set `debugMode: true` to enable verbose logs during development |
| **Accessibility** | TalkBack (Android) and VoiceOver (iOS) with content descriptions, live-region announcements, and focus management |
| **Lifecycle Events** | Streams for `onTapped`, `onClosed`, `onExpanded`, `onCollapsed`, `onDragStart`, `onDragEnd` |
| **Permission Gate** | `FloatyPermissionGate` widget that shows a fallback until overlay permission is granted |
| **Programmatic Control** | `expandChatHead()`, `collapseChatHead()`, `addChatHead()`, `removeChatHead()`, `resizeContent()` |
| **Foreground Service** | Overlay persists across app switches (Android) |
| **Overlay Survival** | Overlay survives app death: service-owned engine, connection detection, action queueing, proxy RPC, and automatic reconnection (Android) |
| **State Channel** | `FloatyStateChannel<T>` for type-safe bidirectional state sync with JSON serialization |
| **Action Routing** | `FloatyActionRouter` for typed action dispatch with handler registration and offline queueing |
| **Proxy Services** | `FloatyProxyHost` + `FloatyProxyClient` for request/response RPC between main app and overlay |

---

## Convenience Helpers

The plugin ships helpers at different levels of abstraction. Pick the one that
fits your use case. You can always switch later.

> **Imports:** the everyday helpers (`FloatyHostKit`, `FloatyOverlayKit`,
> `FloatyMessenger`, `FloatyConnectionState`, the action / stream types
> (`FloatyAction`, `ActionKey`, `StreamKey`), and the builder widgets)
> all come from `package:floaty_chatheads/floaty_chatheads.dart`. The
> three low-level primitives (`FloatyActionRouter`,
> `FloatyStateChannel`, `FloatyProxyHost`/`FloatyProxyClient`) live in
> `package:floaty_chatheads/advanced.dart`. Snippets below that use the
> primitives directly need both imports.

| Need | Use | Complexity |
|---|---|---|
| Bootstrap an overlay entry point | `FloatyOverlayApp.run()` / `.runScoped()` | Beginner |
| Launch with auto permission handling and every option | `Floaty` | Beginner |
| Lifecycle-aware show/close tied to a widget | `FloatyControllerWidget` / `FloatyController` | Beginner |
| Auto-wired overlay context with all streams | `FloatyScope` / `FloatyOverlayScope` | Intermediate |
| Display incoming overlay data reactively (main app) | `FloatyDataBuilder<T>` | Intermediate |
| Build an overlay with zero lifecycle code | `FloatyOverlayBuilder<T>` | Intermediate |
| Type-safe messaging with custom models | `FloatyMessenger<T>` | Intermediate |
| Bidirectional state sync (JSON-based) | `FloatyStateChannel<T>` | Advanced |
| Typed action dispatch with offline queueing | `FloatyActionRouter` | Advanced |
| Overlay-to-app request/response RPC | `FloatyProxyHost` / `FloatyProxyClient` | Advanced |
| All-in-one communication bundle | `FloatyHostKit` / `FloatyOverlayKit` | Advanced |

### `FloatyOverlayApp`: one-liner overlay bootstrap

Replaces 5 lines of entry-point boilerplate with one call:

```dart
@pragma('vm:entry-point')
void overlayMain() => FloatyOverlayApp.run(const MyOverlayWidget());
```

Handles `ensureInitialized()`, `FloatyOverlay.setUp()`, and wraps your
widget in a `MaterialApp`. Accepts optional `theme` and `navigatorObservers`.

Use `runScoped()` to additionally wrap the child in a `FloatyScope`, so
`FloatyScope.of(context)` works everywhere inside the overlay:

```dart
@pragma('vm:entry-point')
void overlayMain() => FloatyOverlayApp.runScoped(const MyOverlayWidget());
```

### `Floaty`: one-call launch with every option

Combines permission check + request + show into a single `Future<bool>`,
and exposes the full option surface as named parameters:

```dart
final shown = await Floaty.show(
  title: 'My Chathead',
  size: ContentSizePreset.card,
  panelAnchor: PanelAnchor.auto,
  iconWidget: const CircleAvatar(child: Text('JD')),
  persistOnAppClose: true,
);
```

Also provides `Floaty.toggle()` (show/close with one call), `Floaty.close()`,
`Floaty.expand()` / `Floaty.collapse()`, `Floaty.updateBadge()`,
`Floaty.send()` / `Floaty.onData` and `Floaty.onClosed`.

### `FloatyController`: lifecycle-aware declarative control

A `ChangeNotifier`-based controller that manages the chathead lifecycle.
Automatically handles show/close tied to widget lifecycle:

```dart
FloatyControllerWidget(
  entryPoint: 'overlayMain',
  assets: const ChatHeadAssets(
    icon: IconSource.asset('assets/icon.png'),
  ),
  sizePreset: ContentSizePreset.card,
  onData: (data) => print('Got: $data'),
  child: MyPageContent(),
)
```

Use the `builder` parameter for reactive re-rendering based on controller state:

```dart
FloatyControllerWidget(
  entryPoint: 'overlayMain',
  assets: const ChatHeadAssets(
    icon: IconSource.asset('assets/icon.png'),
  ),
  builder: (context, controller) => ElevatedButton(
    onPressed: controller.toggle,
    child: Text(controller.isActive ? 'Close' : 'Show'),
  ),
)
```

Or use the controller directly for fine-grained control:

```dart
final controller = FloatyController(
  entryPoint: 'overlayMain',
  assets: const ChatHeadAssets(
    icon: IconSource.asset('assets/icon.png'),
  ),
  onError: (e, st) => debugPrint('Error: $e'),
);
await controller.show();
await controller.toggle();
await controller.sendData({'action': 'refresh'});
```

### `FloatyScope`: auto-wired overlay context

An `InheritedWidget` that subscribes to **all** overlay streams and rebuilds
when any event fires. No manual stream wiring needed:

```dart
@pragma('vm:entry-point')
void overlayMain() => FloatyOverlayApp.runScoped(const MyOverlay());

// Inside MyOverlay:
final scope = FloatyScope.of(context);
Text('Last message: ${scope.lastMessage}');
Text('Palette primary: ${scope.palette?.primary}');
```

Exposes: `lastMessage`, `messages`, `lastTappedId`, `lastClosedId`,
`lastExpandedId`, `lastCollapsedId`, `lastDragStart`, `lastDragEnd`,
and `palette`.

### `FloatyDataBuilder<T>`: main-app reactive builder

Subscribes to `FloatyChatheads.onData` and reduces incoming messages into
typed state. No manual `StreamSubscription`, `setState`, or `dispose`:

```dart
FloatyDataBuilder<int>(
  initialData: 0,
  onData: (count, raw) => raw is Map ? raw['count'] as int : count,
  builder: (context, count) => Text('$count'),
)
```

### `FloatyOverlayBuilder<T>`: overlay-side zero-boilerplate builder

Handles `setUp()`, stream subscriptions, `mounted` guards, and `dispose()`
automatically. Turns overlay widgets into stateless declarations:

```dart
class MyOverlay extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return FloatyOverlayBuilder<int>(
      initialState: 0,
      onData: (count, data) =>
          data is Map ? data['count'] as int : count,
      onTapped: (count, id) => count + 1,
      builder: (context, count) => Text('$count'),
    );
  }
}
```

### `FloatyMessenger<T>`: type-safe messaging

Eliminates raw `Object?` casting with a serializer/deserializer pair:

```dart
// Main app side:
final messenger = FloatyMessenger<ChatMessage>(
  serialize: (msg) => msg.toJson(),
  deserialize: ChatMessage.fromJson,
);
messenger.send(ChatMessage(text: 'Hello!'));
messenger.messages.listen((ChatMessage msg) => print(msg.text));

// Overlay side:
final messenger = FloatyMessenger<ChatMessage>.overlay(
  serialize: (msg) => msg.toJson(),
  deserialize: ChatMessage.fromJson,
);
```

### `FloatyStateChannel<T>`: type-safe bidirectional state sync

Synchronises a shared state object between the main app and overlay with
automatic JSON serialization:

```dart
// Main app side:
final channel = FloatyStateChannel<MyState>(
  toJson: (s) => s.toJson(),
  fromJson: MyState.fromJson,
  initialState: MyState(),
);
await channel.setState(MyState(counter: 42));
channel.onStateChanged.listen((state) => print(state.counter));
```

### `FloatyActionRouter`: typed action dispatch with queueing

Register named action handlers and dispatch typed `FloatyAction` objects.
On the overlay side, actions are automatically queued when the main app is
disconnected and flushed on reconnection.

Define an `ActionKey` as a `static const` on each action class so the
routing string and `fromJson` cannot drift apart:

```dart
class IncrementAction extends FloatyAction {
  IncrementAction({required this.amount});

  factory IncrementAction.fromJson(Map<String, dynamic> json) =>
      IncrementAction(amount: json['amount'] as int);

  static const key =
      ActionKey<IncrementAction>('increment', IncrementAction.fromJson);

  final int amount;

  @override
  String get type => key.type;

  @override
  Map<String, dynamic> toJson() => {'amount': amount};
}

// Main app side, register handlers via the key:
import 'package:floaty_chatheads/advanced.dart'; // for FloatyActionRouter
final router = FloatyActionRouter();
router.on(IncrementAction.key, (action) => counter += action.amount);

// Overlay side, dispatch (queues if disconnected):
final router = FloatyActionRouter.overlay();
router.dispatch(IncrementAction(amount: 5));
```

> The Kits (`FloatyHostKit` / `FloatyOverlayKit`) wrap the router, state
> channel, and proxy together so you don't need to import
> `advanced.dart` for everyday use, only when you need a primitive
> directly.

### `FloatyProxyHost` / `FloatyProxyClient`: overlay-to-app RPC

Expose named services from the main app that the overlay can call:

```dart
// Main app side, register a service:
final host = FloatyProxyHost();
host.register('time', (method, params) {
  return {'iso': DateTime.now().toIso8601String()};
});

// Overlay side, call the service:
final client = FloatyProxyClient();
final result = await client.call('time', 'now',
  fallback: () => {'iso': 'offline'},
);
```

### `FloatyHostKit` / `FloatyOverlayKit`: all-in-one communication bundle

Bundles `FloatyStateChannel`, `FloatyActionRouter`, and `FloatyProxyHost/Client`
into a single object. One `kit` instance replaces three separate setups:

```dart
// Main app side:
final kit = FloatyHostKit<MyState>(
  stateToJson: (s) => s.toJson(),
  stateFromJson: MyState.fromJson,
  initialState: MyState(),
);
kit.onAction(IncrementAction.key, (action) => counter += action.amount);
kit.registerService('time', (method, params) {
  return {'iso': DateTime.now().toIso8601String()};
});
await kit.setState(MyState(counter: 42));
```

### `FloatyOverlayScope<S>`: zero-boilerplate typed overlay scope

Combines `FloatyOverlayKit` with automatic stream management in a single
widget. Handles `setUp()`, subscriptions, state sync, connection tracking,
and `dispose()`. Access the kit from descendants via `FloatyOverlayScope.of`:

```dart
@pragma('vm:entry-point')
void overlayMain() => FloatyOverlayApp.run(
  FloatyOverlayScope<MyState>(
    stateToJson: (s) => s.toJson(),
    stateFromJson: MyState.fromJson,
    initialState: MyState(),
    builder: (context, kit, state, connected) {
      return Text('Count: ${state.counter}');
    },
  ),
);
```

### `FloatyConnectionState`: main app connection tracking

Overlay-side utility that tracks whether the main app is connected.
Useful for showing connection indicators and adapting UI:

```dart
// Check current state:
if (FloatyConnectionState.isMainAppConnected) { ... }

// React to changes:
FloatyConnectionState.onConnectionChanged.listen((connected) {
  setState(() => _online = connected);
});
```

---

## Pre-built Overlay Widgets

Drop-in widgets for common overlay use cases. No custom UI needed.

### `FloatyMiniPlayer`

A media player overlay with play/pause, next/previous, progress bar,
and album art support:

```dart
@pragma('vm:entry-point')
void playerOverlay() => FloatyOverlayApp.run(
  FloatyMiniPlayer(
    title: 'Now Playing',
    subtitle: 'Artist Name',
    isPlaying: true,
    progress: 0.4,
    onPlayPause: () => FloatyOverlay.shareData({'action': 'toggle'}),
    onClose: FloatyOverlay.closeOverlay,
  ),
);
```

### `FloatyNotificationCard`

A toast/notification-style card with icon, title, body, and action buttons:

```dart
@pragma('vm:entry-point')
void notifOverlay() => FloatyOverlayApp.run(
  FloatyNotificationCard(
    title: 'New Message',
    body: 'You have 3 unread messages',
    icon: Icons.message,
    actions: [
      FloatyNotificationAction(label: 'View', onPressed: () {}),
      FloatyNotificationAction(label: 'Dismiss', onPressed: FloatyOverlay.closeOverlay),
    ],
  ),
);
```

---

## Theming

Pass a `ChatHeadTheme` to `showChatHead()` to customise the native bubble appearance
and deliver a color palette to your overlay widget:

```dart
await FloatyChatheads.showChatHead(
  // ...
  theme: ChatHeadTheme(
    badgeColor: Colors.deepPurple.toARGB32(),
    badgeTextColor: Colors.white.toARGB32(),
    bubbleBorderColor: Colors.deepPurpleAccent.toARGB32(),
    bubbleBorderWidth: 2,
    bubbleShadowColor: Colors.black54.toARGB32(),
    closeTintColor: Colors.redAccent.toARGB32(),
    overlayPalette: {
      'primary': Colors.deepPurple.toARGB32(),
      'secondary': Colors.amber.toARGB32(),
      'surface': Colors.white.toARGB32(),
    },
  ),
);
```

In the overlay, consume the palette via the stream or the static getter:

```dart
FloatyOverlay.setUp();

// Static access.
final primary = FloatyOverlay.palette?.primary;

// Reactive updates.
FloatyOverlay.onPaletteChanged.listen((palette) {
  setState(() => _bg = palette.surface ?? Colors.white);
});
```

---

## Size Presets

Instead of specifying raw pixel dimensions, use a `ContentSizePreset`:

```dart
await FloatyChatheads.showChatHead(
  // ...
  sizePreset: ContentSizePreset.halfScreen,
);
```

| Preset | Width | Height | Good for |
|---|---|---|---|
| `compact` | 160 dp | 200 dp | Small controls, mini player |
| `card` | 300 dp | 400 dp | Chat windows, notification cards |
| `halfScreen` | Full width | Half screen | Dashboards, maps |
| `fullScreen` | Full width | Full height | Full app-like overlays |

---

## Debug Inspector & Logging (Android)

The plugin includes two debug tools to help you during development:

### Debug overlay

Enable the native debug overlay to visualize what is happening under the hood:

```dart
await FloatyChatheads.showChatHead(
  // ...
  debugMode: true,
);
```

The inspector renders directly on the Android `WindowManager` layer (does not
intercept touches) and displays:

- **FPS counter**: frames per second measured via `Choreographer`
- **Spring velocity HUD**: current velocity of the bubble's spring animation
- **State info**: toggled, captured, head count
- **Green bounds rectangles** around each chathead bubble
- **Blue bounds rectangle** around the content panel

Query debug telemetry from Dart:

```dart
final info = await FloatyOverlay.getDebugInfo();
```

### Optional native logs

All native logcat output (tagged `FloatyDebug`) is **silent by default**, so your
production builds will not have any log noise from the plugin. When you need to
debug native behavior, set `debugMode: true` and the plugin will emit detailed
logs covering engine lifecycle, service creation, content panel dimensions, and
window management. Turn it off again by omitting the flag or setting it to
`false`.

---

## Accessibility

All native views ship with built-in TalkBack (Android) and VoiceOver (iOS) support:

- **ChatHead bubbles**: content description updates with badge count
  (e.g. *"Chat bubble, 3 new messages"*), custom accessibility actions
  for expand/collapse and dismiss
- **Close target**: live-region announcement when visible, descriptive label
- **Content panel**: receives focus on expand, announces hide on collapse
- **Collapsed bubble window**: hidden from accessibility tree (the bubble views carry the labels)
- **Debug overlay**: excluded from accessibility

No extra Dart code is required; accessibility is handled at the native layer.
For overlay-side semantics, use Flutter's standard `Semantics` widget (works on
both platforms).

---

## Overlay Survival (Android)

On Android, the overlay can **survive app death**. When the user force-stops or
swipes away the main app, the overlay remains visible and functional:

- The **foreground service** owns the Flutter engine, so the overlay keeps
  running after the main app's process is killed.
- `FloatyConnectionState` detects the disconnect and fires
  `onConnectionChanged` so the overlay can show an offline indicator.
- `FloatyActionRouter` **queues** dispatched actions while disconnected and
  flushes them in order when the main app reconnects.
- `FloatyProxyClient` returns a **fallback value** (or throws
  `FloatyProxyDisconnectedException`) instead of timing out.
- When the main app restarts, the plugin automatically reconnects to the
  existing overlay: queued actions flush, state re-syncs, and proxy calls
  resume.

> **iOS:** Overlay survival does not apply on iOS since the overlay uses an
> app-level `UIWindow` that is tied to the app's process.

---

## Configuration Options

### `showChatHead` parameters

| Parameter | Type | Default | Description | Platform |
|---|---|---|---|---|
| `entryPoint` | `String` | `'overlayMain'` | Top-level Dart function annotated with `@pragma('vm:entry-point')` | Both |
| `entryPointLibrary` | `String?` | `null` | Library URI defining `entryPoint` (`package:my_app/overlay.dart`); `null` = the app's root library | Both |
| `contentWidth` | `int?` | `null` | Content panel width in dp (Android) / pt (iOS) | Both |
| `contentHeight` | `int?` | `null` | Content panel height in dp / pt | Both |
| `assets` | `ChatHeadAssets?` | `null` | Grouped icon configuration (icon, closeIcon, closeBackground) | Android |
| `notification` | `NotificationConfig?` | `null` | Grouped notification configuration (title, icon, visibility) | Android |
| `snap` | `SnapConfig?` | `null` | Grouped snap configuration (edge, margin, persistPosition) | Android |
| `flag` | `OverlayFlag` | `.defaultFlag` | Window behavior flag (e.g. click-through) | Both |
| `enableDrag` | `bool` | `true` | Whether the bubble can be dragged | Both |
| `entranceAnimation` | `EntranceAnimation` | `.none` | How the bubble appears (`pop`, `slideInFromLeft`, `slideInFromRight`, `fadeIn`) | Android |
| `panelAnchor` | `PanelAnchor` | `.below` | Where the expanded panel opens relative to the bubble (`below`, `above`, `auto`). Clamped to screen bounds | Both |
| `theme` | `ChatHeadTheme?` | `null` | Colors, borders, shadows, and overlay palette | Android |
| `sizePreset` | `ContentSizePreset?` | `null` | Named size (overrides `contentWidth` / `contentHeight`) | Both |
| `debugMode` | `bool` | `false` | Enable debug inspector and verbose native logs | Android |
| `autoLaunchOnBackground` | `bool` | `false` | Automatically show the chathead when the app goes to background and dismiss it on foreground | Android |
| `persistOnAppClose` | `bool` | `false` | Keep the overlay alive after the main app process is killed (`START_STICKY`). When `false`, the service stops on disconnect | Android |

---

## iOS Behavior Details

On iOS the overlay is a `UIWindow` at `windowLevel = .alert + 1`:

- The window appears **above** your app but **below** system UI (status bar,
  Control Center)
- It stays visible while your app is in the foreground but **does not persist**
  when the app is backgrounded
- Dragging uses `UIPanGestureRecognizer` with bounds clamping and a 0.2 s
  settle animation. The bubble drags only while collapsed, so the expanded
  panel keeps every touch for its own scrolling and buttons
- Tapping the collapsed bubble fires `FloatyOverlay.onTapped`, as on Android
- Showing the bubble does not take keyboard focus from your app. The
  overlay window becomes key only while expanded and hands focus back on
  collapse and close
- Default position: top-right corner, 16 pt from the right edge, 80 pt from
  the top

Since iOS does not have an equivalent to Android's `SYSTEM_ALERT_WINDOW`, the
overlay cannot float above other apps.

---

## Examples

The example app ships with **19 demo screens** accessible from a gallery page:

| # | Example | What it demonstrates |
|---|---|---|
| 1 | Basic | Show / close / send data, the simplest starting point |
| 2 | Messenger Chat | Two-way messaging between app and overlay |
| 3 | Mini Player | Media controls with play/pause state sync |
| 4 | Quick Actions | Click-through FAB overlay for quick shortcuts |
| 5 | Notification Counter | Badge counter updated reactively |
| 6 | Timer / Stopwatch | Dynamic resize and lap tracking |
| 7 | Multi-Chathead | Multiple Messenger-style bubbles in a row |
| 8 | Dashboard | Near-fullscreen scrollable notes overlay |
| 9 | Messenger Fullscreen | Bubble at top, full chat panel below |
| 10 | Features Showcase | Badge, expand/collapse, lifecycle events |
| 11 | Themed Chathead | Custom colors, border ring, palette delivery |
| 12 | Accessibility | TalkBack labels and large touch targets |
| 13 | Interactive Map | OSM map with action routing, state sync, proxy |
| 14 | Overlay Survival | Kill app; overlay survives, queues actions, reconnects |
| 15 | Todo Survival | Todo list that survives app death with add, toggle, remove |
| 16 | GPS Proxy Stream | One-way push: main app streams simulated GPS to the overlay |
| 17 | Sensor Proxy Streams | Multiple proxy streams: accelerometer + light sensor at 5 Hz |
| 18 | Auto-Launch & Persist | Chathead auto-shows on background, optionally survives app kill |
| 19 | Widget Icons | Widget-based bubble and close icons: static, animated, custom close target |

Run the example:

```bash
cd floaty_chatheads/example
flutter run
```

> **Tip for beginners:** Start with **Example 1 (Basic)**. It is the simplest
> way to see how `showChatHead()` and `shareData()` work together.

---

## Test Suite & Coverage

The plugin ships with **380 Dart tests** across all 4 packages, plus
native unit tests for Android (JUnit) and iOS (XCTest):

| Package | Tests | Status |
|---|---|---|
| `floaty_chatheads` | 329 | All passing |
| `floaty_chatheads_platform_interface` | 47 | All passing |
| `floaty_chatheads_android` | 2 Dart, 9 JVM | All passing |
| `floaty_chatheads_ios` | 2 Dart, 6 XCTest | All passing |

### Coverage (handwritten code, excluding generated files)

| File | Coverage |
|---|---|
| `floaty_chatheads.dart` | 100% |
| `floaty_controller.dart` | 100% |
| `floaty_data_builder.dart` | 100% |
| `floaty_launcher.dart` | 100% |
| `floaty_messenger.dart` | 100% |
| `floaty_overlay.dart` | 100% |
| `floaty_overlay_app.dart` | 100% |
| `floaty_overlay_builder.dart` | 100% |
| `floaty_permission_gate.dart` | 100% |
| `floaty_scope.dart` | 100% |
| `floaty_connection_state.dart` | 100% |
| `floaty_state_channel.dart` | 100% |
| `floaty_action_router.dart` | 100% |
| `floaty_proxy.dart` | 100% |
| `floaty_proxy_stream.dart` | 100% |
| `floaty_channel.dart` | 100% |
| `floaty_mini_player.dart` | 100% |
| `floaty_notification_card.dart` | 100% |
| `testing.dart` | 100% |
| **Overall** | **100%** |

Run tests locally:

```bash
# Main package
cd floaty_chatheads && flutter test

# With coverage
flutter test --coverage

# Platform interface
cd floaty_chatheads_platform_interface && flutter test

# Android JVM unit tests
cd floaty_chatheads/example/android && ./gradlew :floaty_chatheads_android:testDebugUnitTest

# iOS XCTest (RunnerTests in the example app)
cd floaty_chatheads/example/ios && xcodebuild test -workspace Runner.xcworkspace -scheme Runner -destination 'platform=iOS Simulator,name=<simulator name>'
```

### Latency benchmark

`example/integration_test/perf_test.dart` measures show, message round
trip, expand and collapse latency, and how many animated icon frames are
sent. Results for each release are in
[doc/benchmarks.md](doc/benchmarks.md).

---

## Testing Utilities

Import the testing utilities for unit testing overlay-dependent code:

```dart
import 'package:floaty_chatheads/testing.dart';
```

### `FakeFloatyPlatform`

Drop-in replacement for the platform instance. Tracks all method calls:

```dart
final fake = FakeFloatyPlatform();
FloatyChatheadsPlatform.instance = fake;

await FloatyChatheads.showChatHead(entryPoint: 'test');
expect(fake.showChatHeadCalled, isTrue);
expect(fake.lastConfig?.entryPoint, equals('test'));

// Control permission behavior:
fake.permissionGranted = false;
expect(await FloatyChatheads.checkPermission(), isFalse);
```

### `FakeOverlayDataSource`

Simulates overlay events for testing overlay-side widgets:

```dart
final fake = FakeOverlayDataSource();
fake.emitData({'action': 'refresh'});
fake.emitTapped('default');
```

### Quickstart

See [`example/lib/quickstart.dart`](example/lib/quickstart.dart)
for a complete, minimal integration using all the helpers (~120 lines total).

---

## API Reference

### `FloatyChatheads` (main app side)

| Method | Description | Android | iOS |
|---|---|---|---|
| `checkPermission()` | Returns `true` if overlay permission is granted | Yes | Always `true` |
| `requestPermission()` | Opens system settings for overlay permission | Yes | Always `true` |
| `showChatHead({...})` | Launches the chathead with full configuration | Yes | Yes |
| `closeChatHead()` | Closes the chathead and stops the service | Yes | Yes |
| `isActive()` | Whether the overlay is currently visible | Yes | Yes |
| `addChatHead({id, iconAsset})` | Adds another bubble to the group | Yes | Yes |
| `removeChatHead(id)` | Removes a bubble by ID | Yes | Yes |
| `updateBadge(count)` | Sets the badge number (0 hides it) | Yes | No |
| `expandChatHead()` | Programmatically expands the content panel | Yes | No |
| `collapseChatHead()` | Programmatically collapses the content panel | Yes | No |
| `shareData(data)` | Sends data to the overlay | Yes | Yes |
| `onData` | Stream of messages from the overlay | Yes | Yes |
| `dispose()` | Tears down the message channel | Yes | Yes |

### `FloatyConnectionState` (overlay side)

| Member | Description |
|---|---|
| `setUp()` | Registers the connection-state handler (called automatically by `FloatyOverlay.setUp()`) |
| `isMainAppConnected` | Whether the main app is currently connected (`bool`) |
| `onConnectionChanged` | `Stream<bool>` that fires on connect/disconnect transitions |
| `dispose()` | Tears down the handler and stream |

### `FloatyStateChannel<T>` (both sides)

| Member | Description |
|---|---|
| `FloatyStateChannel(...)` | Main-app constructor with `toJson`, `fromJson`, `initialState` |
| `FloatyStateChannel.overlay(...)` | Overlay constructor |
| `setState(T state)` | Sends the full state to the other side |
| `updateState(Map<String, dynamic>)` | Sends a partial update (merged on the receiver) |
| `onStateChanged` | `Stream<T>` of incoming state updates |
| `currentState` | The latest state value |
| `dispose()` | Tears down handler and stream |

### `FloatyActionRouter` (both sides)

| Member | Description |
|---|---|
| `FloatyActionRouter()` | Main-app constructor |
| `FloatyActionRouter.overlay(...)` | Overlay constructor with optional `maxQueueSize`, `overflowStrategy` |
| `on<A>(ActionKey<A>, handler)` | Registers a handler for the action class identified by the key |
| `off<A>(ActionKey<A>)` | Removes the handler associated with the key |
| `dispatch(FloatyAction)` | Sends an action (queues if overlay is disconnected) |
| `queueLength` | Number of actions currently queued |
| `dispose()` | Tears down handler, stream, and connection subscription |

### `FloatyProxyHost` / `FloatyProxyClient`

| Member | Description |
|---|---|
| `FloatyProxyHost()` | Main-app side, exposes services to the overlay |
| `register(service, handler)` | Registers a named service whose handler takes `(method, params)` and returns a result |
| `FloatyProxyClient()` | Overlay side, calls services on the main app |
| `call(service, method, {params, timeout, fallback})` | Calls a service; returns fallback or throws `FloatyProxyDisconnectedException` if offline |
| `dispose()` | Tears down handler and pending completers |

### `FloatyOverlay` (overlay side)

| Method | Description | Android | iOS |
|---|---|---|---|
| `setUp()` | Initializes the overlay message handler (call once) | Yes | Yes |
| `onData` | Stream of messages from the main app | Yes | Yes |
| `onTapped` / `onClosed` / `onExpanded` / `onCollapsed` | Lifecycle event streams | Yes | Yes |
| `onDragStart` / `onDragEnd` | Drag event streams with position info | Yes | Yes |
| `onPaletteChanged` | Stream of palette updates from the host | Yes | No |
| `palette` | Current `OverlayColorPalette` (nullable) | Yes | No |
| `resizeContent(w, h)` | Resizes the content panel from inside the overlay | Yes | Yes |
| `updateFlag(flag)` | Changes the window flag (e.g. click-through) | Yes | Yes |
| `updateBadge(count)` | Updates the badge from the overlay side | Yes | No |
| `closeOverlay()` | Closes the overlay from inside | Yes | Yes |
| `getOverlayPosition()` | Returns the current overlay position | Yes | Yes |
| `getDebugInfo()` | Returns debug telemetry (debug mode only) | Yes | No |
| `shareData(data)` | Sends data to the main app | Yes | Yes |
| `dispose()` | Tears down handlers | Yes | Yes |

---

## Architecture

```
floaty_chatheads/                    # Main package (what you import)
  lib/src/
    floaty_chatheads.dart            # FloatyChatheads static class
    floaty_overlay.dart              # FloatyOverlay + OverlayColorPalette
    floaty_data_builder.dart         # Main-app reactive builder (reducer pattern)
    floaty_overlay_builder.dart      # Overlay zero-boilerplate builder
    floaty_overlay_app.dart          # One-liner overlay bootstrap (run / runScoped)
    floaty_controller.dart           # Lifecycle-aware controller (child / builder)
    floaty_permission_gate.dart      # Permission gate widget
    floaty_connection_state.dart     # Main-app connection tracking (overlay side)
    floaty_state_channel.dart        # Bidirectional type-safe state sync
    floaty_action_router.dart        # Typed action dispatch + offline queueing
    floaty_proxy.dart                # Overlay-to-app RPC (host + client)

floaty_chatheads_platform_interface/ # Shared contract (you don't touch this)
  lib/src/models/
    chat_head_config.dart            # Configuration model
    chat_head_theme.dart             # Theming model
    content_size_preset.dart         # Size preset enum

floaty_chatheads_android/            # Android native code
  android/src/main/kotlin/
    FloatyChatheadsPlugin.kt         # Plugin entry point
    floating_chathead/
      ChatHead.kt                    # Bubble view (badge, border, a11y)
      ChatHeads.kt                   # Layout manager + spring physics
      Close.kt                      # Close-target view
      DebugOverlayView.kt           # Debug inspector overlay
    services/
      FloatyContentJobService.kt     # Foreground service + Pigeon host
    utils/
      Managment.kt                   # Shared state (theme, debug, springs)

floaty_chatheads_ios/                # iOS native code
  ios/.../Sources/
    FloatyChatheadsPlugin.swift      # UIWindow overlay + pan gesture
    FloatyChatheadsApi.g.swift       # Pigeon-generated Swift bindings
```

Communication uses **Pigeon** (a code-generation tool by the Flutter team) for
type-safe platform channels on both platforms, plus a `BasicMessageChannel`
relay for data messages between the main app and overlay.

---

## Migrating from 2.x to 3.0

3.0 is a breaking release focused on making integration boring.

| | 2.x | 3.0 |
|---|---|---|
| Flutter / Dart | `>=3.27.0` / `^3.6.0` | **`>=3.47.0` / `^3.13.0`** |
| iOS deployment target | 14.0 | **15.0** (Flutter 3.47 minimum) |
| Android Kotlin | Kotlin Gradle Plugin (dual-compat) | **Built-in Kotlin** (AGP 9+) |
| Launcher | `FloatyLauncher.show(sizePreset: x)` | **`Floaty.show(size: x)`** |

1. Bump your app to Flutter 3.47+ and set the iOS deployment target to 15.0.
2. `FloatyLauncher.show(...)` becomes `Floaty.show(...)`; rename
   `sizePreset:` to `size:`. Every other parameter keeps its name.
   `FloatyLauncher.toggle` becomes `Floaty.toggle`.
3. If your overlay entry point lives outside `main.dart`, pass
   `entryPointLibrary: 'package:<your_app>/<file>.dart'`. It used to fail
   silently.
4. Delete any `<uses-permission>` entries you added for this plugin; the
   plugin's manifest declares them all (now including `POST_NOTIFICATIONS`).
5. Android 13+ users will now be asked for notification permission the
   first time a chathead is shown, so the foreground notification appears.

## Migrating from 1.x to 2.0

2.0 is a breaking release focused on modernizing the toolchain and
adding compile-time type safety to action/stream routing. The
behavioral surface (show/close, drag, snap, expand/collapse, app-death
survival) is unchanged.

### Platform-floor bumps

| Floor | 1.x | 2.0 |
|---|---|---|
| Dart SDK | `^3.4.0` | `^3.0.0` |
| Flutter | `>=3.22.0` | `>=3.10.0` |
| Android `minSdk` | 23 | **24** |
| iOS deployment | 13.0 | **14.0** |

If you're consuming this plugin in an existing app, bump
`IPHONEOS_DEPLOYMENT_TARGET` to 14.0 in your Xcode project and
`minSdk` to 24 in `android/app/build.gradle[.kts]`.

### Typed `ActionKey` and `StreamKey`

The string-keyed `router.on<X>('name', fromJson: ..., handler: ...)` and
`FloatyProxyStream<T>(name: ..., toJson: ...)` are gone. Define keys once
on the action / data class:

```diff
 class IncrementAction extends FloatyAction {
+  static const key = ActionKey<IncrementAction>(
+    'increment', IncrementAction.fromJson);
   // ...
-  @override String get type => 'increment';
+  @override String get type => key.type;
 }

-router.on<IncrementAction>(
-  'increment',
-  fromJson: IncrementAction.fromJson,
-  handler: (a) => counter += a.amount,
-);
+router.on(IncrementAction.key, (a) => counter += a.amount);
```

```diff
+static final gpsKey = StreamKey<GpsCoord>(
+  name: 'gps',
+  toJson: (c) => c.toJson(),
+  fromJson: GpsCoord.fromJson,
+);
-final gps = FloatyProxyStream<GpsCoord>(
-  name: 'gps', toJson: (c) => c.toJson());
+final gps = FloatyProxyStream(gpsKey);
```

### Slimmer main barrel + `advanced.dart`

The main barrel
(`package:floaty_chatheads/floaty_chatheads.dart`) no longer exports
the low-level primitives `FloatyActionRouter`, `FloatyStateChannel`,
`FloatyProxyHost`, or `FloatyProxyClient`. They moved to a separate
opt-in barrel:

```dart
import 'package:floaty_chatheads/advanced.dart'; // for direct primitives
```

Most apps should keep using `FloatyHostKit` / `FloatyOverlayKit` from
the main barrel, which still bundle all three. Only add the
`advanced.dart` import in files that instantiate the primitives
directly.

### iOS: Swift Package Manager

The plugin ships a `Package.swift` and the example app uses SPM (no
Podfile). If your downstream app still uses CocoaPods that continues to
work, because the plugin's `.podspec` is still in place. To move to SPM, run
`pod deintegrate` in your `ios/` directory, delete the Podfile +
`Podfile.lock` + `Pods/`, and let Flutter resolve the plugin through
SPM on the next `flutter run`.

### Android: Kotlin Gradle Plugin

The Android plugin sticks with the legacy
`id "kotlin-android"` + `android { kotlinOptions { jvmTarget = '11' } }`
pattern so it builds on every Flutter version with Kotlin support
(3.10 onward). On Flutter 3.44+ this plugin will be listed in the
"applies Kotlin Gradle Plugin" warning. The warning is informational
on current Flutter releases; when it becomes a hard error, this
plugin will migrate to Built-in Kotlin in a major version bump.

---

## Migration from `floaty_chathead`

This package (`floaty_chatheads`) is the successor to the original
[`floaty_chathead`](https://pub.dev/packages/floaty_chathead) plugin.
It is a **complete rewrite**, not a drop-in upgrade.

### What changed

| Area | `floaty_chathead` (old) | `floaty_chatheads` (new) |
|---|---|---|
| **Architecture** | Single package | Federated (main + platform_interface + android + ios) |
| **Platform channels** | Method channel | Pigeon-generated type-safe APIs |
| **iOS support** | None | Full support |
| **Theming** | None | Badge, border, shadow, close tint, overlay palette |
| **Size presets** | None | `compact`, `card`, `halfScreen`, `fullScreen` |
| **Debug tooling** | None | FPS counter, spring HUD, bounds, message log, optional logging |
| **Accessibility** | None | Full TalkBack + VoiceOver support |
| **Multi-bubble** | None | Messenger-style row with add/remove by ID |
| **Badge counter** | None | Native badge, updatable from main app or overlay |
| **Expand / Collapse** | None | Programmatic + accessibility actions |
| **Snap behavior** | Basic | Spring-based with configurable edge, margin, persistence |
| **Entrance animations** | None | Pop, slide-in, fade-in |
| **Overlay messaging** | Basic | Bidirectional streams + palette delivery |

### How to migrate

1. Replace `floaty_chathead` with `floaty_chatheads: ^3.1.0` in your `pubspec.yaml`.
2. Update imports from `package:floaty_chathead/...` to `package:floaty_chatheads/floaty_chatheads.dart`.
3. Replace method calls with the new static API on `FloatyChatheads` and `FloatyOverlay`.
4. Add Android manifest permissions if not already present (see [Quick Start](#2-platform-setup)).
5. Review the [Configuration Options](#configuration-options) for new parameters.

---

## Acknowledgements

- **[flutter_overlay_window](https://pub.dev/packages/flutter_overlay_window)** by Saad Farhan.
  This project draws significant inspiration from `flutter_overlay_window` for the
  approach to hosting Flutter widgets inside system overlay windows.

- **[Facebook Rebound](https://github.com/facebookarchive/rebound)**: the Android
  bubble springs keep Rebound's Origami tension, friction, bounciness and speed
  tuning. The plugin used the library until 3.2.0 and now runs its own small
  spring solver with the same tuning.

- **[Very Good CLI](https://github.com/VeryGoodOpenSource/very_good_cli)**: project
  scaffolding and federated plugin structure generated with Very Good CLI.

---

## License

This project is licensed under the MIT License. See [LICENSE](../LICENSE) for details.

[license_badge]: https://img.shields.io/badge/license-MIT-blue.svg
[license_link]: https://opensource.org/licenses/MIT
[very_good_analysis_badge]: https://img.shields.io/badge/style-very_good_analysis-B22C89.svg
[very_good_analysis_link]: https://pub.dev/packages/very_good_analysis
[coverage_badge]: https://img.shields.io/badge/coverage-100%25-brightgreen.svg
[coverage_link]: #test-suite--coverage
[tests_badge]: https://img.shields.io/badge/tests-300%20passed-brightgreen.svg
[tests_link]: #test-suite--coverage
