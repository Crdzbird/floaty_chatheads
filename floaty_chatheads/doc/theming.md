# Theming and accessibility

Back to the [package README](../README.md).

## ChatHeadTheme

`FloatyOptions.theme` colors the native parts of the chathead and sends
a color palette to the overlay. Colors are ARGB integers, so convert
Flutter colors with `toARGB32()`:

```dart
final purpleTheme = FloatyOptions(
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

| Field | Android | iOS | Description |
|---|---|---|---|
| `badgeColor` | Yes | Yes | Badge background; red by default. |
| `badgeTextColor` | Yes | Yes | Badge number; white by default. |
| `bubbleBorderColor` | Yes | Yes | Ring around the bubble. |
| `bubbleBorderWidth` | Yes | Yes | Width of the ring. |
| `bubbleShadowColor` | Yes | Yes | Bubble shadow. |
| `closeTintColor` | Yes | No | Tint of the close target; iOS has no close target. |
| `overlayPalette` | Yes | Yes | Named colors delivered to the overlay. |

## Using the palette in the overlay

The palette arrives in the overlay as an `OverlayColorPalette`. Read it
once, listen for changes, or get it from `FloatyScope`:

```dart
class ThemedPanel extends StatelessWidget {
  const ThemedPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = FloatyScope.of(context).palette;
    return ColoredBox(
      color: palette?.surface ?? Colors.white,
      child: Text(
        'Themed',
        style: TextStyle(color: palette?.primary ?? Colors.black),
      ),
    );
  }
}

void watchPalette() {
  debugPrint('Primary now: ${FloatyOverlay.palette?.primary}');
  FloatyOverlay.onPaletteChanged.listen(
    (palette) => debugPrint('Primary changed: ${palette.primary}'),
  );
}
```

`OverlayColorPalette` has getters for the keys `primary`, `secondary`,
`surface`, `background`, `onPrimary`, `onSecondary`, `onSurface`,
`error` and `onError`. Any other key is read with `palette['custom']`.

For the overlay's own Material theme, pass `theme:` to
`FloatyOverlayApp.run`.

On iOS the collapsed bubble is drawn by your overlay (see
[the collapsed bubble](ios.md#the-collapsed-bubble)), so color it in
Flutter, for example with `FloatyBubble(color: ...)`.

## Accessibility

The native views ship with TalkBack (Android) and VoiceOver (iOS)
support; no Dart code is needed.

- **Bubble:** the label includes the badge count (for example "Chat
  bubble, 3 new messages"), with custom actions to expand, collapse and
  dismiss on Android. The iOS label and badge text are localizable.
- **Close target (Android):** announced when it appears, with a
  descriptive label.
- **Panel:** takes focus when it expands and announces when it hides.
  On iOS, VoiceOver reaches the panel's contents.
- **Collapsed bubble window and debug overlay:** hidden from the
  accessibility tree, since the bubble views carry the labels.
- **Reduce Motion (iOS):** entrance animations fade instead of moving.

### Custom spoken text

`FloatyOptions.semantics` takes a `ChatHeadSemantics` to replace or
translate what TalkBack and VoiceOver read. Every field is optional, and
a field you leave unset keeps the built-in English text, so a chathead
without `semantics` sounds exactly as before.

```dart
const support = FloatyOptions(
  semantics: ChatHeadSemantics(
    label: 'Support chat',
    hint: 'Double tap to open the conversation',
    badge: '{count} unread messages',
    expandedAnnouncement: 'Support chat opened',
    collapsedAnnouncement: 'Support chat minimized',
  ),
);
await Floaty.showWith(support);
```

In `badge`, the `{count}` placeholder (`ChatHeadSemantics.countPlaceholder`)
is replaced with the badge number, so `updateBadge(3)` reads "3 unread
messages".

| Field | Android | iOS | Built-in text |
|---|---|---|---|
| `label` | Yes | Yes | "Chat bubble" plus the bubble ID on Android. A set label replaces the whole default. |
| `hint` | Yes | Yes | None. Read after the label. |
| `badge` | Yes | Yes | "{count} new messages" (Android), "{count} notifications" (iOS). |
| `expandAction` | Yes | Yes | "Expand chat". |
| `collapseAction` | Yes | Yes | "Collapse chat". |
| `closeAction` | Yes | Yes | "Close chat bubble". |
| `closeTarget` | Yes | No | "Close target. Drop here to dismiss." |
| `panel` | Yes | No | "Chat content panel". |
| `expandedAnnouncement` | Yes | Yes | "Chat expanded". |
| `collapsedAnnouncement` | Yes | Yes | "Chat collapsed". |
| `dragAnnouncement` | Yes | No | "Dragging chat bubble". |
| `closeTargetAnnouncement` | Yes | No | "Close target visible". |
| `panelHiddenAnnouncement` | Yes | No | "Content panel hidden". |

`closeTarget`, `dragAnnouncement`, `closeTargetAnnouncement` and
`panelHiddenAnnouncement` are Android only, since iOS has no close
target. TalkBack speaks `closeTarget` when a dragged bubble snaps onto
the close target, so phrase it as what happens on release. `panel` is Android only too: on iOS, VoiceOver reads the panel's
own Flutter content, so label it with `Semantics` inside the overlay.
On iOS the expanded and collapsed announcements are spoken only when you
set them.

### Closing the panel with a screen reader

While the panel is open, TalkBack's Back gesture and VoiceOver's escape
gesture (a two-finger scrub) first pop the overlay's own route, as Back
does in an app. When the overlay has no route left to pop, they collapse
the panel.

### Labels of extra bubbles

Bubbles added with `Floaty.addChatHead` can carry their own label, so
TalkBack tells them apart:

```dart
await Floaty.addChatHead(id: 'ana', label: 'Chat with Ana');
```

A bubble without `label` uses `ChatHeadSemantics.label`, then the
built-in text. This is Android only, since iOS shows a single bubble.

Inside the overlay, use Flutter's `Semantics` widget as in any app.
