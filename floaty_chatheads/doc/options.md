# Showing and configuring the chathead

Everything about how the chathead looks and behaves is one `const`
value, `FloatyOptions`, passed to `Floaty.showWith` or
`Floaty.toggleWith`. This page lists every field and the calls that act
on a visible chathead.

Back to the [package README](../README.md).

## Showing

```dart
const chat = FloatyOptions(
  title: 'Chat',
  size: ContentSizePreset.halfScreen,
  snap: SnapConfig(edge: SnapEdge.left),
);

Future<void> showChat() async {
  final shown = await Floaty.showWith(chat);
  if (!shown) {
    debugPrint('Overlay permission denied.');
  }
}

Future<void> showChatWithInspector() async {
  await Floaty.showWith(chat.copyWith(debugMode: true));
}
```

- `Floaty.showWith([options])` checks the overlay permission on Android,
  asks for it when needed, then shows the chathead. It returns `false`
  when the user denies the permission. On iOS it always shows.
- `Floaty.toggleWith([options])` shows the chathead when it is closed and
  closes it when it is open. It returns `true` when the chathead ends up
  visible.
- A bare `Floaty.showWith()` uses the defaults below.
- `copyWith` cannot clear a nullable field back to `null`; build a new
  `FloatyOptions` for that.
- Calling `showWith` again while the chathead is visible reuses the
  running overlay engine when the entry point is the same.

## FloatyOptions fields

| Field | Type | Default | Platform | Description |
|---|---|---|---|---|
| `entryPoint` | `String` | `'overlayMain'` | Both | Name of the `@pragma('vm:entry-point')` overlay function. |
| `entryPointLibrary` | `String?` | `null` | Both | Library URI of `entryPoint` when it is not in `main.dart`, for example `'package:my_app/overlay.dart'`. |
| `title` | `String?` | `null` | Android | Notification title. Shorthand for `notification`, which wins when both are set. |
| `size` | `ContentSizePreset?` | `card` | Both | Named panel size. Ignored when `contentWidth` or `contentHeight` is set. |
| `contentWidth` | `int?` | `null` | Both | Exact panel width in dp (Android) or points (iOS). |
| `contentHeight` | `int?` | `null` | Both | Exact panel height in dp or points. |
| `panelAnchor` | `PanelAnchor` | `below` | Both | Where the expanded panel opens relative to the bubble. |
| `entranceAnimation` | `EntranceAnimation` | `none` | Both | How the bubble first appears. |
| `flag` | `OverlayFlag` | `defaultFlag` | Both | Window behavior, for example click-through. |
| `enableDrag` | `bool` | `true` | Both | Whether the user can drag the bubble. |
| `theme` | `ChatHeadTheme?` | `null` | Both | Bubble, badge and close target colors plus the overlay palette. See [theming](theming.md). |
| `semantics` | `ChatHeadSemantics?` | `null` | Both | TalkBack and VoiceOver text of the chathead; unset fields keep the built-in English text. See [accessibility](theming.md#accessibility). |
| `snap` | `SnapConfig?` | `null` | Both | Snap edge, margin and position persistence. |
| `assets` | `ChatHeadAssets?` | `null` | Android | Image icons for the bubble and the close target, used when `icon` sets no widget. |
| `notification` | `NotificationConfig?` | `null` | Android | Foreground service notification. |
| `icon` | `FloatyIconOptions` | no widget icon | Android | Widget and animated icons for the bubble and the close target. |
| `autoLaunchOnBackground` | `bool` | `false` | Android | Show the chathead when the app goes to the background and hide it when the app returns. |
| `persistOnAppClose` | `bool` | `false` | Android | Keep the overlay alive after the app process is killed. |
| `stayReadyInForeground` | `bool` | `false` | Android | With `autoLaunchOnBackground`, keep the service running without a window while the app is in the foreground, so the chathead also shows when the app is swiped away from Recents. |
| `debugMode` | `bool` | `false` | Both | Android: native debug inspector and verbose logs. iOS: console logs. |
| `readyTimeout` | `Duration` | 10 seconds | Both | How long to wait for the overlay to report ready. `Duration.zero` disables the check. |
| `keepEngineWarm` | `Duration?` | `null` | Both | How long the overlay engine stays alive after close, so the next show is instant. `null` disposes it at once. |

## Size

| Preset | Width | Height | Good for |
|---|---|---|---|
| `compact` | 160 | 200 | Small controls, a mini player |
| `card` | 300 | 400 | Chat windows, notification cards |
| `halfScreen` | Full width | Half the screen | Dashboards, maps |
| `fullScreen` | Full width | Full height | App-like overlays |

Sizes are in dp on Android and points on iOS. On iOS the panel stays
inside the scene's safe area, and on both platforms a panel larger than
the screen is shrunk so it never covers the bubble.

The overlay can change its own size with
`FloatyOverlay.resizeContent(width, height)`. It accepts the same
values as the presets on both platforms: `-2` is half the screen and `0`
or less fills it.

## Panel anchor

`PanelAnchor.below` (default) opens the panel under the bubble,
`PanelAnchor.above` opens it over the bubble (on Android the expanded
bubble row moves to the bottom of the screen to make room), and
`PanelAnchor.auto` picks below when there is room and above otherwise,
once per expand. The panel is always kept on screen.

## Snapping

```dart
const snapping = FloatyOptions(
  snap: SnapConfig(edge: SnapEdge.right, margin: 8, persistPosition: true),
);
```

| `SnapConfig` field | Default | Description |
|---|---|---|
| `edge` | `SnapEdge.both` | `both` snaps to the nearest side, `left` and `right` always snap to that side, `none` leaves the bubble where it is released. |
| `margin` | `-10` | Distance from the edge in dp or points. Negative values let the bubble hang over the edge. |
| `persistPosition` | `false` | Save the position and restore it on the next show. On iOS a saved position is checked against the current screen. |

## Entrance animations and flags

`EntranceAnimation` is `none`, `pop` (scale spring), `slideFromEdge`
(slides in from the bubble's own side) or `fade`. iOS uses a fade
instead of motion when Reduce Motion is on.

`OverlayFlag` is `defaultFlag` (interactive), `clickThrough` (the
overlay ignores touches) or `focusPointer` (the overlay can take
keyboard focus). The overlay can switch it at run time with
`FloatyOverlay.updateFlag`.

## Icons

On Android the bubble and the close target are native views drawing
bitmaps. You can give them Flutter widgets, which the plugin renders to
images offscreen, through `FloatyOptions.icon`:

```dart
const avatarIcon = FloatyOptions(
  icon: FloatyIconOptions(
    widget: CircleAvatar(
      backgroundColor: Colors.indigo,
      child: Text('JD', style: TextStyle(color: Colors.white)),
    ),
  ),
);
```

An animated icon is a builder that receives a value from 0.0 to 1.0:

```dart
final spinningIcon = FloatyOptions(
  icon: FloatyIconOptions(
    builder: (t) => Transform.rotate(
      angle: t * 6.28,
      child: const Icon(Icons.sync, color: Colors.white, size: 50),
    ),
    animate: true,
    fps: 24,
    loop: true,
  ),
);
```

With `loop: true` one cycle is rendered once and the Android bubble
repeats it natively, so no frames cross the channel while it spins. Use
it when the icon depends only on the animation value. Without `loop`,
frames are rendered and sent at `fps` for as long as the animation runs.
`Floaty.stopIconAnimation()`, `Floaty.startIconAnimation()` and
`Floaty.isIconAnimating` control a running animation.

The close target can be a widget too:

```dart
final customClose = FloatyOptions(
  icon: FloatyIconOptions(
    widget: const CircleAvatar(child: Text('JD')),
    closeWidget: const DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(colors: [Colors.red, Colors.orange]),
      ),
      child: Center(
        child: Icon(Icons.delete_outline, color: Colors.white, size: 32),
      ),
    ),
    closeBackgroundWidget: DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white24, width: 2),
        color: Colors.black26,
      ),
    ),
  ),
);
```

| `FloatyIconOptions` field | Default | Description |
|---|---|---|
| `widget` | `null` | Static bubble icon. |
| `builder` | `null` | Animated bubble icon; wins over `widget`. |
| `closeWidget` | `null` | Close target icon. |
| `closeBackgroundWidget` | `null` | Close target background. |
| `animate` | `false` | Start the `builder` animation once the chathead shows. |
| `loop` | `false` | Render one cycle once and repeat it natively. |
| `fps` | `24` | Animation frames per second. |
| `size` | `80` | Logical size the widgets are laid out at. |
| `pixelRatio` | `3` | Pixel ratio the widgets are rasterised at. |
| `duration` | 1 second | Length of one animation cycle. |

Icon priority is `builder`, then `widget`, then `FloatyOptions.assets`,
then the built-in icons. To use image files instead, pass
`ChatHeadAssets`, where each icon is an `IconSource`:

```dart
const imageIcons = FloatyOptions(
  assets: ChatHeadAssets(
    icon: IconSource.asset('assets/bubble.png'),
    closeIcon: IconSource.asset('assets/close.png'),
    closeBackground: IconSource.network('https://example.com/close_bg.png'),
  ),
);
```

`IconSource.bytes(Uint8List)` takes encoded image bytes, and
`widgetToIconSource(widget, size: 80)` renders a widget into one.
`IconSource.network` needs the `INTERNET` permission in release builds.

To change the icon of a visible bubble yourself, render a widget with
`FloatyWidgetRenderer` from `package:floaty_chatheads/advanced.dart` and
pass the pixels to `Floaty.updateIcon`:

```dart
Future<void> showUnreadIcon(int unread) async {
  final image = await FloatyWidgetRenderer.toRgbaByteData(
    CircleAvatar(child: Text('$unread')),
    size: 80,
  );
  await Floaty.updateIcon(
    rgbaBytes: image.bytes.buffer.asUint8List(),
    width: image.width,
    height: image.height,
  );
}
```

iOS does not use any of these: its collapsed bubble is the overlay's
own Flutter view. Draw the bubble there with `FloatyBubble`, see the
[iOS guide](ios.md#the-collapsed-bubble).

## Notification

On Android the overlay runs in a foreground service, which needs a
notification. `title` is the short form; `NotificationConfig` sets
everything:

```dart
const withNotification = FloatyOptions(
  notification: NotificationConfig(
    title: 'Chat is open',
    description: 'Tap to return to the app',
    iconAsset: 'assets/notification_icon.png',
    visibility: NotificationVisibility.visibilityPrivate,
  ),
);
```

The channel name and the default "is running" text are string
resources you can override, see the [Android guide](android.md#foreground-service-and-notification).

## Faster shows

Three opt-in settings cut the time to a visible, responsive chathead:

```dart
Future<void> prepareChat() async {
  await Floaty.prewarm();
}

const warmChat = FloatyOptions(keepEngineWarm: Duration(seconds: 30));
```

- `Floaty.prewarm({entryPoint, entryPointLibrary})` starts the overlay
  engine ahead of time, for example when the screen that can show the
  chathead opens. The next show with that entry point skips engine
  startup.
- `keepEngineWarm` keeps the engine for a while after close, so showing
  again is instant.
- `FloatyIconOptions.loop` avoids sending icon frames, see
  [Icons](#icons).

`showWith` also starts the engine while widget icons render, and
returns as soon as the overlay announces it is listening. Measured
numbers are in [benchmarks.md](benchmarks.md).

## Controlling a visible chathead

| Call | Description |
|---|---|
| `Floaty.close()` | Closes the chathead. Does nothing when it is closed. |
| `Floaty.isActive()` | Whether the chathead is visible. |
| `Floaty.expand()` / `Floaty.collapse()` | Opens or closes the panel. |
| `Floaty.updateBadge(count)` | Sets the badge number; `0` hides it. |
| `Floaty.onClosed` | Emits the chathead ID when the overlay closes, natively or by itself. |
| `Floaty.ensurePermission()` | Checks the overlay permission and asks for it when needed. |
| `Floaty.checkPermission()` / `Floaty.requestPermission()` | Checks, or asks for, the overlay permission on its own. Always `true` on iOS. |
| `Floaty.updateIcon(rgbaBytes:, width:, height:)` | Replaces the bubble icon with raw RGBA pixels (Android). |
| `Floaty.startIconAnimation()` / `Floaty.stopIconAnimation()` | Starts or pauses the animated icon; `Floaty.isIconAnimating` tells which. |
| `Floaty.prewarm()` | Starts the overlay engine early. |

## Several bubbles

On Android you can add bubbles next to the first one, Messenger style.
Each bubble has an ID, and its icon is an `IconSource` or a widget:

```dart
Future<void> addContact() async {
  await Floaty.addChatHead(
    id: 'alice',
    iconWidget: const CircleAvatar(child: Text('A')),
    label: 'Chat with Alice',
  );
}

Future<void> removeContact() async {
  await Floaty.removeChatHead('alice');
}
```

`addChatHead` also takes `iconSource`, `iconSize` (default 80) and
`iconPixelRatio` (default 3). `label` is what TalkBack reads for that
bubble; without it the bubble uses `ChatHeadSemantics.label`, then the
built-in text. The overlay learns which bubble was tapped
from the ID on `FloatyOverlay.onTapped`. iOS shows a single bubble, and
both calls do nothing there.

## FloatyController

`FloatyController` is a `ChangeNotifier` that ties the chathead to a
screen. Create it in `initState`, dispose it in `dispose`, and rebuild
with a `ListenableBuilder`:

```dart
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late final FloatyController controller = FloatyController(
    options: const FloatyOptions(title: 'Chat'),
    onData: (data) => debugPrint('Overlay said: $data'),
    onError: (error, stack) => debugPrint('Chathead error: $error'),
  );

  @override
  void dispose() {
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

`show()`, `close()` and `toggle()` route through `Floaty`, so they
handle the permission. `isActive` follows native closes too, such as a
drag to the close target. `sendData` sends to the overlay, and
`autoShow: true` shows the chathead as soon as the controller is created.
