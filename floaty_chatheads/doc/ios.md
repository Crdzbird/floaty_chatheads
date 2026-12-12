# iOS guide

iOS has no equivalent of Android's system overlay permission, so the
chathead is an in-app overlay: a window above your app's own windows.
The Dart API is the same; this page explains what differs.

Back to the [package README](../README.md).

## Requirements

- iOS 15.0 or later.
- Works with Swift Package Manager (the default) and CocoaPods.
- No permissions, `Info.plist` keys or Podfile edits.

To move an existing app from CocoaPods to Swift Package Manager, run
`pod deintegrate` in `ios/`, delete the `Podfile`, `Podfile.lock` and
`Pods/`, and let Flutter resolve the plugin on the next `flutter run`.

## The overlay window

- The overlay is a `UIWindow` at `windowLevel = .alert + 1`, attached to
  the scene of your app's key window (or the active foreground scene).
  It sits above your app and below system UI such as the status bar and
  Control Center.
- It is visible while your app is in the foreground and does not float
  above other apps or the home screen.
- The bubble and the panel stay inside the scene's safe area. The snap
  margin still lets the bubble hang over the side edges.
- Without a saved position the bubble starts at the right edge (offset
  by the snap margin), 80 points from the top.
- When the scene disconnects, the overlay closes and `Floaty.onClosed`
  fires.

## The collapsed bubble

On Android the bubble is a native view and the overlay's Flutter view
only appears in the expanded panel. On iOS there is one Flutter view:
the collapsed bubble is the overlay's own view laid out at bubble size,
and expanding grows the same view into the panel.

A panel built for 300 by 400 points looks broken when squeezed into a
small circle, so tell the overlay what to draw while it is small:

```dart
@pragma('vm:entry-point')
void chatOverlay() => FloatyOverlayApp.run(
  const ChatPanel(),
  bubble: const FloatyBubble(label: 'Chat'),
);
```

- `bubble:` on `FloatyOverlayApp.run` and `runScoped` replaces the
  child whenever the overlay is smaller than `FloatyBubble.compactSize`
  (120 points) on either axis.
- `FloatyBubble` draws a circle with the first letter of `label` (or a
  chat icon), in `color` or the theme's primary color. Any widget works
  as `bubble:`, so you can draw an avatar, an unread count or an
  animation there.
- `FloatySimplePanel` already switches to a `FloatyBubble` for its
  title below the same size.
- Android lays the overlay out only at panel size, so `bubble:` has no
  effect there and one entry point serves both platforms.

Because the bubble is Flutter, `FloatyIconOptions`, `ChatHeadAssets`
and `Floaty.updateIcon` are not used on iOS, and
animated icons do not run. Animate the `bubble:` widget instead.

## Touches, focus and gestures

- The bubble drags only while collapsed, so the expanded panel receives
  every touch for its own lists, sliders and buttons.
- Tapping the collapsed bubble expands it and fires
  `FloatyOverlay.onTapped`, as on Android. A tap outside the expanded
  panel collapses it.
- A released bubble coasts with the drag's velocity and snaps to its
  edge with an interruptible spring. Reduce Motion is respected.
- Showing the bubble does not take keyboard focus from your app. The
  overlay window becomes key only while expanded and hands focus back on
  collapse and close.

## Rotation and resizes

On iOS 16 and later, rotation and Split View or Stage Manager resizes
keep a collapsed bubble on the same edge at the same relative height,
and lay out an expanded panel again, shrinking it to the safe area when
needed. A position saved with `persistPosition` is stored in
`UserDefaults` and checked against the current screen when restored.

## Limitations

| Feature | iOS behavior |
|---|---|
| Overlay above other apps | Not possible; the overlay is part of your app. |
| `persistOnAppClose`, overlay survival | Not applicable; the overlay ends with your app. |
| `autoLaunchOnBackground` | Not applicable; the overlay is hidden with your app. |
| `stayReadyInForeground` | Not applicable; iOS gives apps no way to draw over other apps, so there is nothing to keep ready. |
| `notification` and `title` | Not used; there is no foreground service. |
| Several bubbles | One bubble. `Floaty.addChatHead` and `Floaty.removeChatHead` do nothing. |
| Close target | None. Close with `Floaty.close` or `FloatyOverlay.closeOverlay`, for example from a close button in the panel. |
| Widget and animated icons | Not used; draw the bubble with `bubble:`. |
| `ChatHeadTheme.closeTintColor` | Not used. The other theme fields apply. |
| Debug inspector | None. `debugMode` prints diagnostics to the console, and `FloatyOverlay.getDebugInfo()` returns window, badge and snap state. |
| Permissions | `checkPermission`, `requestPermission` and `Floaty.ensurePermission` return `true`. |

Badges, expand and collapse from Dart, entrance animations, snapping,
panel anchors, size presets, `resizeContent`, `updateFlag`, theming and
all messaging work as on Android.
