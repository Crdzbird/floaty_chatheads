# Migration guide

Back to the [package README](../README.md).

- [Migrating from 3.x to 4.0](#migrating-from-3x-to-40)
- [3.3.0: moving to FloatyOptions](#330-moving-to-floatyoptions)
- [Migrating from 2.x to 3.0](#migrating-from-2x-to-30)
- [Migrating from 1.x to 2.0](#migrating-from-1x-to-20)
- [Migrating from floaty_chathead](#migrating-from-floaty_chathead)

## Migrating from 3.x to 4.0

4.0.0 removes every API that 3.3.0 deprecated and leaves a smaller
public API. Upgrade all four packages to 4.0.0 together. The easiest
path is to move to 3.3.0 first and fix its deprecation warnings: code
that builds on 3.3.0 without them needs only the `FloatyChatheads` and
duplicate instance changes below.

### Checklist

| Removed in 4.0.0 | Use instead |
|---|---|
| `Floaty.show(...)` with named parameters | `Floaty.showWith(FloatyOptions(...))`, see [Floaty.show and Floaty.toggle](#floatyshow-and-floatytoggle) |
| `Floaty.toggle(...)` with named parameters | `Floaty.toggleWith(FloatyOptions(...))` |
| `FloatyChatheads` | `Floaty`, see [FloatyChatheads is gone](#floatychatheads-is-gone) |
| The option parameters and getters of `FloatyController` (`entryPoint`, `sizePreset`, `theme`, `snap` and the rest) | `FloatyController(options: FloatyOptions(...))` and `controller.options`, see [FloatyController](#floatycontroller) |
| `FloatyControllerWidget` | A `FloatyController` and a `ListenableBuilder`, see [FloatyControllerWidget](#floatycontrollerwidget) |
| `FloatyMessenger` | `Floaty.send` and `Floaty.onData`, or a Kit, see [FloatyMessenger](#floatymessenger) |
| `FloatyDataBuilder` | A `StreamBuilder` on `Floaty.onData`, see [FloatyDataBuilder](#floatydatabuilder) |
| `FloatyOverlayBuilder` | `FloatyOverlayScope` or `FloatyScope`, see [FloatyOverlayBuilder](#floatyoverlaybuilder) |
| `FloatyPermissionGate(checkInterval: ...)` | Remove the argument; the gate re-checks once a second and on resume |
| `renderWidgetToImage`, `renderWidgetToPngByteData`, `renderWidgetToRgbaByteData`, `renderWidgetToBytes` | `FloatyWidgetRenderer.toImage`, `toPngByteData`, `toRgbaByteData`, `toPngBytes` from `package:floaty_chatheads/advanced.dart` |
| `testImageEncoder` | `FloatyWidgetRenderer.testImageEncoder` from `package:floaty_chatheads/testing.dart` |
| `FloatyMiniPlayer`, `FloatyNotificationCard`, `FloatyNotificationAction` | The same widgets from `floaty_chatheads_widgets`, see [Ready-made widgets](#ready-made-widgets) |

Before and after code for most rows is in the
[3.3.0 section](#330-moving-to-floatyoptions) below.

### FloatyChatheads is gone

`FloatyChatheads` is no longer exported. The members 3.3.0 kept moved to
`Floaty`:

| 3.x | 4.0 |
|---|---|
| `FloatyChatheads.checkPermission()` | `Floaty.checkPermission()` |
| `FloatyChatheads.requestPermission()` | `Floaty.requestPermission()` |
| `FloatyChatheads.isIconAnimating` | `Floaty.isIconAnimating` |
| `FloatyChatheads.startIconAnimation()` | `Floaty.startIconAnimation()` |
| `FloatyChatheads.stopIconAnimation()` | `Floaty.stopIconAnimation()` |
| `FloatyChatheads.updateChatHeadIcon(rgbaBytes: b, width: w, height: h)` | `Floaty.updateIcon(rgbaBytes: b, width: w, height: h)` |
| `FloatyChatheads.dispose()` | Nothing. `Floaty.close()` already stops the icon animation, and the close listener needs no cleanup. |

The members deprecated in 3.3.0 map as in the
[3.3.0 table](#floatychatheads). Before:

```dart
Future<void> pauseIcon() async {
  if (!await FloatyChatheads.checkPermission()) {
    await FloatyChatheads.requestPermission();
  }
  FloatyChatheads.stopIconAnimation();
}
```

After:

```dart
Future<void> pauseIcon() async {
  if (!await Floaty.checkPermission()) {
    await Floaty.requestPermission();
  }
  Floaty.stopIconAnimation();
}
```

When you only want the permission, `Floaty.ensurePermission()` checks
and asks in one call.

### Ready-made widgets

`FloatyMiniPlayer`, `FloatyNotificationCard` and
`FloatyNotificationAction` live in the new `floaty_chatheads_widgets`
package. Their constructors did not change. Add the dependency:

```yaml
dependencies:
  floaty_chatheads: ^4.0.0
  floaty_chatheads_widgets: ^4.0.0
```

and import it next to the main package:

```dart
import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:floaty_chatheads_widgets/floaty_chatheads_widgets.dart';
import 'package:material_ui/material_ui.dart';

@pragma('vm:entry-point')
void overlayMain() => FloatyOverlayApp.run(
  const FloatyNotificationCard(title: 'New message', icon: Icons.message),
);
```

### One instance per channel prefix

`FloatyStateChannel`, `FloatyActionRouter`, `FloatyProxyHost` and
`FloatyProxyClient` each own one channel prefix in their isolate
(`FloatyProxyHost` and `FloatyProxyClient` share one), and the Kits own
all three. In 3.x a second live instance silently took the prefix over,
with only a debug-mode log, and the first one stopped receiving
messages. 4.0 throws a `StateError` in every build mode instead. Dispose
the old instance before creating a new one, and do not create
standalone primitives next to a Kit on the same side.

## 3.3.0: moving to FloatyOptions

3.3.0 breaks nothing. It adds one way to configure a chathead
(`FloatyOptions`), one messaging path (`Floaty.send` and `Floaty.onData`
plus the Kits), and deprecates the APIs these replace. Deprecated APIs
keep working until 4.0.0, so you can move one call at a time. Upgrade
all four packages to 3.3.0 together.

### Floaty.show and Floaty.toggle

The named parameters move into a `const` `FloatyOptions` value. Before:

```dart
await Floaty.show(
  title: 'Chat',
  size: ContentSizePreset.card,
  snap: const SnapConfig(edge: SnapEdge.right),
  persistOnAppClose: true,
);
await Floaty.toggle(title: 'Chat');
```

After:

```dart
const chat = FloatyOptions(
  title: 'Chat',
  size: ContentSizePreset.card,
  snap: SnapConfig(edge: SnapEdge.right),
  persistOnAppClose: true,
);

Future<void> showChat() async {
  await Floaty.showWith(chat);
  await Floaty.toggleWith(chat);
}
```

The icon parameters move into `FloatyIconOptions`:

| Old parameter | New field |
|---|---|
| `iconWidget` | `icon: FloatyIconOptions(widget: ...)` |
| `iconBuilder` | `icon: FloatyIconOptions(builder: ...)` |
| `closeIconWidget` | `icon: FloatyIconOptions(closeWidget: ...)` |
| `closeBackgroundWidget` | `icon: FloatyIconOptions(closeBackgroundWidget: ...)` |
| `animateIcon` | `icon: FloatyIconOptions(animate: ...)` |
| `iconAnimationFps` | `icon: FloatyIconOptions(fps: ...)` |
| `iconSize` | `icon: FloatyIconOptions(size: ...)` |
| `iconPixelRatio` | `icon: FloatyIconOptions(pixelRatio: ...)` |
| `iconAnimationDuration` | `icon: FloatyIconOptions(duration: ...)` |
| `iconAnimationLoop` | `icon: FloatyIconOptions(loop: ...)` |

Every other parameter keeps its name.

### FloatyChatheads

`FloatyChatheads` keeps permission checks, icon animation control,
`updateChatHeadIcon` and `dispose`. Everything else moved to `Floaty`:

| Deprecated | Use |
|---|---|
| `FloatyChatheads.showChatHead(...)` | `Floaty.showWith(FloatyOptions(...))` |
| `FloatyChatheads.closeChatHead()` | `Floaty.close()` |
| `FloatyChatheads.prewarm()` | `Floaty.prewarm()` |
| `FloatyChatheads.isActive()` | `Floaty.isActive()` |
| `FloatyChatheads.addChatHead(...)` | `Floaty.addChatHead(...)` |
| `FloatyChatheads.removeChatHead(id)` | `Floaty.removeChatHead(id)` |
| `FloatyChatheads.updateBadge(count)` | `Floaty.updateBadge(count)` |
| `FloatyChatheads.expandChatHead()` | `Floaty.expand()` |
| `FloatyChatheads.collapseChatHead()` | `Floaty.collapse()` |
| `FloatyChatheads.shareData(data)` | `Floaty.send(data)` |
| `FloatyChatheads.onData` | `Floaty.onData` |
| `FloatyChatheads.onClosed` | `Floaty.onClosed` |

Before:

```dart
await FloatyChatheads.showChatHead(
  entryPoint: 'overlayMain',
  sizePreset: ContentSizePreset.halfScreen,
  iconWidget: const CircleAvatar(child: Text('JD')),
);
await FloatyChatheads.shareData({'count': 1});
```

After:

```dart
Future<void> showDashboard() async {
  await Floaty.showWith(
    const FloatyOptions(
      size: ContentSizePreset.halfScreen,
      icon: FloatyIconOptions(widget: CircleAvatar(child: Text('JD'))),
    ),
  );
  await Floaty.send({'count': 1});
}
```

Two differences to know about:

- `showChatHead` never asked for the overlay permission; `showWith`
  does. If you check the permission yourself first, nothing changes for
  your users.
- `showChatHead` had no default size (`sizePreset: null`), while
  `FloatyOptions.size` defaults to `ContentSizePreset.card`. Pass
  `size: null` to keep the old native default.

### FloatyController

The option parameters of the constructor, and the getters with the same
names, move into `options:`. Before:

```dart
final controller = FloatyController(
  entryPoint: 'chatOverlay',
  sizePreset: ContentSizePreset.card,
  persistOnAppClose: true,
);
```

After:

```dart
final controller = FloatyController(
  options: const FloatyOptions(
    entryPoint: 'chatOverlay',
    size: ContentSizePreset.card,
    persistOnAppClose: true,
  ),
);
```

Read `controller.options.entryPoint` where you read
`controller.entryPoint` before. Note the rename from `sizePreset` to
`size`.

### FloatyControllerWidget

Use a `FloatyController` owned by your `State` and a
`ListenableBuilder`. Before:

```dart
FloatyControllerWidget(
  entryPoint: 'overlayMain',
  sizePreset: ContentSizePreset.card,
  onData: (data) => debugPrint('Got: $data'),
  builder: (context, controller) => ElevatedButton(
    onPressed: controller.toggle,
    child: Text(controller.isActive ? 'Close' : 'Show'),
  ),
)
```

After:

```dart
class ChatButton extends StatefulWidget {
  const ChatButton({super.key});

  @override
  State<ChatButton> createState() => _ChatButtonState();
}

class _ChatButtonState extends State<ChatButton> {
  late final FloatyController controller = FloatyController(
    options: const FloatyOptions(size: ContentSizePreset.card),
    onData: (data) => debugPrint('Got: $data'),
    autoShow: true,
  );

  @override
  void dispose() {
    unawaited(controller.close());
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) => ElevatedButton(
      onPressed: controller.toggle,
      child: Text(controller.isActive ? 'Close' : 'Show'),
    ),
  );
}
```

`autoShow: true` and the `close()` in `dispose` reproduce the widget's
show on mount and close on unmount. Leave them out if the button alone
should control the chathead. `unawaited` comes from `dart:async`.

### FloatyMessenger

Send JSON and decode it on the way in. Before:

```dart
final messenger = FloatyMessenger<ChatMessage>(
  serialize: (m) => m.toJson(),
  deserialize: ChatMessage.fromJson,
);
await messenger.send(const ChatMessage('Hello'));
messenger.messages.listen((m) => debugPrint(m.text));
```

After, in the main app (the overlay uses `FloatyOverlay.shareData` and
`FloatyOverlay.onData` the same way):

```dart
Stream<ChatMessage> get chatMessages => Floaty.onData
    .where((raw) => raw is Map<String, dynamic>)
    .map((raw) => ChatMessage.fromJson(raw! as Map<String, dynamic>));

Future<void> sendHello() => Floaty.send(const ChatMessage('Hello').toJson());
```

For typed messages with routing, use actions on a `FloatyHostKit` and
`FloatyOverlayKit`, see [messaging](messaging.md#the-kits).

### FloatyDataBuilder

Listen to `Floaty.onData` with a `StreamBuilder`, or in a `State` when
you accumulate values. Before:

```dart
FloatyDataBuilder<int>(
  initialData: 0,
  onData: (count, raw) => raw is Map ? raw['count'] as int : count,
  builder: (context, count) => Text('$count'),
)
```

After:

```dart
final counter = StreamBuilder<Object?>(
  stream: Floaty.onData,
  builder: (context, snapshot) {
    final raw = snapshot.data;
    final count = raw is Map ? raw['count'] as int : 0;
    return Text('$count');
  },
);
```

For shared typed state, `FloatyHostKit.onStateChanged` and
`FloatyHostKit.state` replace the reducer entirely.

### FloatyOverlayBuilder

Use `FloatyOverlayScope` for typed state, or `FloatyScope` and the
`FloatyOverlay` streams for raw events. Before:

```dart
FloatyOverlayBuilder<int>(
  initialState: 0,
  onData: (count, data) => data is Map ? data['count'] as int : count,
  builder: (context, count) => Text('$count'),
)
```

After, with the overlay started by `FloatyOverlayApp.runScoped`:

```dart
class CountText extends StatelessWidget {
  const CountText({super.key});

  @override
  Widget build(BuildContext context) {
    final message = FloatyScope.of(context).lastMessage;
    final count = message is Map ? message['count'] as int : 0;
    return Text('$count');
  }
}
```

### FloatyPermissionGate.checkInterval

Remove the argument. The gate re-checks once a second while the app is
in the foreground and whenever it resumes.

### Render helpers and testImageEncoder

The top-level render functions move to `FloatyWidgetRenderer` in
`package:floaty_chatheads/advanced.dart`, and the test hook to
`FloatyWidgetRenderer.testImageEncoder` in
`package:floaty_chatheads/testing.dart`:

| Deprecated | Use |
|---|---|
| `renderWidgetToImage(widget, size: s)` | `FloatyWidgetRenderer.toImage(widget, size: s)` |
| `renderWidgetToPngByteData(widget, size: s)` | `FloatyWidgetRenderer.toPngByteData(widget, size: s)` |
| `renderWidgetToRgbaByteData(widget, size: s)` | `FloatyWidgetRenderer.toRgbaByteData(widget, size: s)` |
| `renderWidgetToBytes(widget, size: s)` | `FloatyWidgetRenderer.toPngBytes(widget, size: s)` |
| `testImageEncoder = ...` | `FloatyWidgetRenderer.testImageEncoder = ...` |

`widgetToIconSource` stays in the main barrel.

### FloatyMiniPlayer, FloatyNotificationCard, FloatyNotificationAction

These widgets keep working in 3.x and move to the
`floaty_chatheads_widgets` package in 4.0.0, see
[Ready-made widgets](#ready-made-widgets).

### Other 3.3.0 changes

- The platform interface no longer falls back to a `MethodChannel` when
  no platform package registered itself. On platforms other than
  Android and iOS every call now throws. This only matters if you call
  the plugin on web or desktop, or write your own platform package.
- The Android foreground service is now `FloatyOverlayService` (it was
  `FloatyContentJobService`). The plugin declares it for you; update
  only manifest entries of your own that name the old class, such as a
  `tools:node` override. Settings saved by 3.2.0 are still read.
- iOS draws the badge as a rounded pill again.
- New `FloatyBubble` and a `bubble:` parameter on `FloatyOverlayApp.run`
  and `runScoped` for the collapsed iOS bubble, see the
  [iOS guide](ios.md#the-collapsed-bubble).

## Migrating from 2.x to 3.0

3.0 was a breaking release focused on making integration boring.

| | 2.x | 3.0 |
|---|---|---|
| Flutter / Dart | `>=3.27.0` / `^3.6.0` | `>=3.47.0` / `^3.13.0` |
| iOS deployment target | 14.0 | 15.0 (Flutter 3.47 minimum) |
| Android Kotlin | Kotlin Gradle Plugin | Built-in Kotlin (AGP 9 or later) |
| Launcher | `FloatyLauncher.show(sizePreset: x)` | `Floaty.show(size: x)` |

1. Move your app to Flutter 3.47 or later and set the iOS deployment
   target to 15.0.
2. `FloatyLauncher.show(...)` became `Floaty.show(...)`, with
   `sizePreset:` renamed to `size:`, and `FloatyLauncher.toggle` became
   `Floaty.toggle`. From 3.3.0 on, use `Floaty.showWith` and
   `Floaty.toggleWith` with a `FloatyOptions` instead (see above).
3. If your overlay entry point lives outside `main.dart`, pass
   `entryPointLibrary: 'package:<your_app>/<file>.dart'`. It used to fail
   silently.
4. Delete any `<uses-permission>` entries you added for this plugin; the
   plugin's manifest declares them all, now including
   `POST_NOTIFICATIONS`.
5. Android 13 and later users are asked for the notification permission
   the first time a chathead is shown, so the foreground notification
   appears.

## Migrating from 1.x to 2.0

2.0 modernized the toolchain and added compile-time type safety to
action and stream routing. Show and close, drag, snap, expand and
collapse, and app-death survival did not change.

### Platform floors

| Floor | 1.x | 2.0 |
|---|---|---|
| Dart SDK | `^3.4.0` | `^3.0.0` |
| Flutter | `>=3.22.0` | `>=3.10.0` |
| Android `minSdk` | 23 | 24 |
| iOS deployment | 13.0 | 14.0 |

Set `IPHONEOS_DEPLOYMENT_TARGET` to 14.0 in your Xcode project and
`minSdk` to 24 in `android/app/build.gradle[.kts]`. (3.0 later raised
these floors again, see above.)

### Typed ActionKey and StreamKey

The string-keyed `router.on<X>('name', fromJson: ..., handler: ...)` and
`FloatyProxyStream<T>(name: ..., toJson: ...)` are gone. Define keys
once, on the action or data class:

```diff
 class IncrementAction extends FloatyAction {
+  static const key = ActionKey<IncrementAction>(
+    'increment', IncrementAction.fromJson);
   ...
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
+final gpsKey = StreamKey<GpsCoord>(
+  name: 'gps',
+  toJson: (c) => c.toJson(),
+  fromJson: GpsCoord.fromJson,
+);
-final gps = FloatyProxyStream<GpsCoord>(
-  name: 'gps', toJson: (c) => c.toJson());
+final gps = FloatyProxyStream(gpsKey);
```

### Slimmer main barrel and advanced.dart

The main barrel no longer exports `FloatyActionRouter`,
`FloatyStateChannel`, `FloatyProxyHost` or `FloatyProxyClient`. Import
them from `package:floaty_chatheads/advanced.dart`. Most apps keep
using `FloatyHostKit` and `FloatyOverlayKit` from the main barrel, which
bundle all of them.

### iOS: Swift Package Manager

The plugin ships a `Package.swift`. CocoaPods apps keep working through
the `.podspec`. To move to Swift Package Manager, see the
[iOS guide](ios.md#requirements).

## Migrating from floaty_chathead

`floaty_chatheads` is the successor of the original
[`floaty_chathead`](https://pub.dev/packages/floaty_chathead) plugin. It
is a complete rewrite, not a drop-in upgrade.

| Area | `floaty_chathead` | `floaty_chatheads` |
|---|---|---|
| Architecture | Single package | Federated: main, platform interface, Android, iOS |
| Platform channels | Method channel | Pigeon-generated type-safe APIs |
| iOS | Not supported | Supported |
| Theming | None | Badge, border, shadow, close tint, overlay palette |
| Size presets | None | `compact`, `card`, `halfScreen`, `fullScreen` |
| Debug tooling | None | FPS counter, spring HUD, bounds, message log, optional logs |
| Accessibility | None | TalkBack and VoiceOver |
| Several bubbles | None | Messenger-style row with add and remove by ID (Android) |
| Badge counter | None | Native badge, set from the app or the overlay |
| Expand and collapse | None | From Dart and through accessibility actions |
| Snapping | Basic | Springs with configurable edge, margin and persistence |
| Entrance animations | None | Pop, slide from edge, fade |
| Messaging | Basic | Raw data, Kits, proxy streams, palette delivery |

To migrate:

1. Replace `floaty_chathead` with `floaty_chatheads: ^4.0.0` in your
   `pubspec.yaml`.
2. Import `package:floaty_chatheads/floaty_chatheads.dart`.
3. Show the chathead with `Floaty.showWith` and build the overlay with
   `FloatyOverlayApp.run`, as in the [README](../README.md#hello-world).
4. Remove the manifest permissions you added for the old plugin; this
   one declares its own.
5. Review [the options](options.md) for what you can configure.
