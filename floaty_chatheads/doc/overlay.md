# Building the overlay

The overlay runs in its own Flutter engine, not inside your app's widget
tree. It starts from a top-level entry point function, has its own state,
and reaches the main app only through messages. This page covers the
overlay side.

Back to the [package README](../README.md).

## The entry point

```dart
@pragma('vm:entry-point')
void overlayMain() => FloatyOverlayApp.run(
  const ChatPanel(),
  bubble: const FloatyBubble(label: 'Chat'),
);
```

- The function must be top level and marked
  `@pragma('vm:entry-point')`, or release builds tree-shake it.
- Its name is `FloatyOptions.entryPoint` (default `'overlayMain'`).
- When it is not in the file with `main()`, set
  `FloatyOptions.entryPointLibrary` to its library URI.

## FloatyOverlayApp

`FloatyOverlayApp.run(child)` replaces the usual boilerplate: it calls
`WidgetsFlutterBinding.ensureInitialized()` and `FloatyOverlay.setUp()`,
then runs a `MaterialApp` whose home is `child`.

| Parameter | Description |
|---|---|
| `child` | The overlay panel. |
| `bubble` | Widget drawn instead of `child` while the overlay is smaller than `FloatyBubble.compactSize` (120), which is the collapsed bubble on iOS. Android draws its bubble natively and never lays the overlay out that small. |
| `theme` | `ThemeData` of the `MaterialApp`. |
| `debugBanner` | Shows the debug banner; defaults to `false`. |
| `navigatorObservers` | Forwarded to the `MaterialApp`. |

`FloatyOverlayApp.runScoped(child)` takes the same parameters and also
wraps `child` in a `FloatyScope`.

If you write your own entry point instead, call `FloatyOverlay.setUp()`
before `runApp`. Without it the overlay never reports ready, and
`Floaty.showWith` throws `FloatyOverlayNotReadyException` after
`readyTimeout`.

## FloatySimplePanel

A ready-made card with an optional title row and a close button:

```dart
@pragma('vm:entry-point')
void inboxOverlay() => FloatyOverlayApp.run(
  const FloatySimplePanel(title: 'Inbox', child: Text('3 new messages')),
);
```

| Parameter | Default | Description |
|---|---|---|
| `child` | required | Content of the card. |
| `title` | `null` | Title shown in the header row. |
| `padding` | 16 on all sides | Inset around `child`. |
| `elevation` | `8` | Card shadow. |
| `borderRadius` | 16 | Corner radius. |
| `backgroundColor` | theme `cardColor` | Card color. |
| `showCloseButton` | `true` | Shows the close icon. |
| `onClose` | `FloatyOverlay.closeOverlay` | Called by the close icon. |

Laid out smaller than 120 on either axis, as in the collapsed iOS
bubble, the panel draws a `FloatyBubble` for its title instead of the
card.

## FloatyBubble

A round bubble with the first letter of `label` (or a chat icon when
`label` is empty), in `color` or the theme's primary color. Pass it as
`bubble:` so iOS shows it while collapsed:

```dart
@pragma('vm:entry-point')
void supportOverlay() => FloatyOverlayApp.runScoped(
  const SupportPanel(),
  bubble: const FloatyBubble(label: 'Support', color: Colors.teal),
);
```

Any widget works as `bubble:`; `FloatyBubble` is a convenient default.
See [the collapsed bubble](ios.md#the-collapsed-bubble) in the iOS guide.

## FloatyScope

`FloatyScope` listens to every overlay stream and rebuilds its
dependents with a fresh snapshot whenever one emits. Use it through
`FloatyOverlayApp.runScoped`:

```dart
class StatusPanel extends StatelessWidget {
  const StatusPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = FloatyScope.of(context);
    return Column(
      children: [
        Text('Last message: ${scope.lastMessage}'),
        Text('Messages so far: ${scope.messages.length}'),
        Text(scope.isMainAppConnected ? 'Online' : 'Offline'),
      ],
    );
  }
}
```

`FloatyScopeData` has `lastMessage`, `messages` (the last 200, oldest
first), `lastTappedId`, `lastClosedId`, `lastExpandedId`,
`lastCollapsedId`, `lastDragStart`, `lastDragEnd`, `palette` and
`isMainAppConnected`. `FloatyScope.maybeOf` returns `null` outside a
scope.

For typed state, actions and RPC on the overlay side, use
`FloatyOverlayScope`, described in [messaging](messaging.md#floatyoverlayscope).

## The FloatyOverlay API

All members are static. `FloatyOverlayApp.run` calls `setUp` for you.

| Member | Description | Android | iOS |
|---|---|---|---|
| `setUp()` | Registers the overlay handlers; safe to call more than once. | Yes | Yes |
| `onData` | Raw data sent by the main app with `Floaty.send`. | Yes | Yes |
| `shareData(data)` | Sends data to the main app's `Floaty.onData`. | Yes | Yes |
| `onTapped`, `onClosed`, `onExpanded`, `onCollapsed` | Streams of chathead IDs. | Yes | Yes |
| `onDragStart`, `onDragEnd` | Streams of `ChatHeadDragEvent` with the ID and position. | Yes | Yes |
| `palette`, `onPaletteChanged` | The `OverlayColorPalette` sent with `ChatHeadTheme.overlayPalette`. | Yes | Yes |
| `resizeContent(width, height)` | Resizes the panel; `-2` is half the screen, `0` or less fills it. | Yes | Yes |
| `updateFlag(flag)` | Changes the `OverlayFlag`, for example to click-through. | Yes | Yes |
| `updateBadge(count)` | Sets the badge from the overlay. | Yes | Yes |
| `closeOverlay()` | Closes the overlay from inside. | Yes | Yes |
| `getOverlayPosition()` | Current `OverlayPosition` of the overlay. | Yes | Yes |
| `getDebugInfo()` | Native state: springs and message log on Android with `debugMode`, window and snap state on iOS. | Yes | Yes |
| `dispose()` | Detaches the palette handler; `setUp` attaches everything again. | Yes | Yes |

On Android, Back while the panel is expanded pops the overlay's own
navigator routes first and collapses the panel when there is nothing
left to pop. Push routes in the overlay as you would in an app.
