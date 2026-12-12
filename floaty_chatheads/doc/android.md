# Android guide

On Android the chathead is a system overlay: it floats above every app,
runs in a foreground service, and can outlive your app's process.

Back to the [package README](../README.md).

## Requirements

- Android 7.0 (API 24) or later.
- Flutter 3.47 or later. The plugin uses Flutter's built-in Kotlin
  support (AGP 9 or later) and applies no Kotlin Gradle Plugin.

## What the plugin merges into your app

The plugin's manifest is merged into yours, so you declare nothing:

- `SYSTEM_ALERT_WINDOW` for the overlay window.
- `FOREGROUND_SERVICE` and `FOREGROUND_SERVICE_SPECIAL_USE` for the
  service that hosts the overlay.
- `POST_NOTIFICATIONS`, so the service notification appears on Android
  13 and later.
- The `FloatyOverlayService` foreground service, with the Android 14
  `specialUse` type and its subtype property.

If you added any of these permissions for an older version of the
plugin, you can delete them.

Two things remain yours:

- **Play Console declaration.** Publishing an app with a `specialUse`
  foreground service asks you to justify it, for example "floating chat
  bubble overlay".
- **`INTERNET`**, only if you use `IconSource.network` in release
  builds.

## Permissions

`Floaty.showWith`, `Floaty.toggleWith` and `FloatyController.show`
check the overlay permission, open the system settings page when it is
missing, and return `false` if the user does not grant it. The first
show on Android 13 and later also asks for the notification permission.

To handle the permission yourself:

```dart
Future<void> askFirst() async {
  final granted = await Floaty.ensurePermission();
  if (!granted) {
    debugPrint('No overlay permission.');
  }
}

Future<void> checkOnly() async {
  final granted = await Floaty.checkPermission();
  if (!granted) {
    await Floaty.requestPermission();
  }
}
```

`FloatyPermissionGate` shows a fallback until the permission is
granted, then swaps to its child. It re-checks once a second while the
app is in the foreground and when the app resumes:

```dart
final gate = FloatyPermissionGate(
  fallback: const ElevatedButton(
    onPressed: Floaty.requestPermission,
    child: Text('Allow floating bubbles'),
  ),
  onPermissionGranted: () => debugPrint('Granted'),
  child: const Text('Ready to show the chathead'),
);
```

On iOS all of these return `true` at once and the gate shows its child.

## Foreground service and notification

The overlay engine lives in `FloatyOverlayService`, a foreground
service, so the overlay stays up while the user switches apps. A
foreground service needs a notification. Set it with
`FloatyOptions.title` or `FloatyOptions.notification`
(see [options](options.md#notification)).

The channel name and the default "is running" text are string
resources. Override them by defining the same names in your app's
`res/values/strings.xml` (and its translations):

```xml
<resources>
    <string name="floaty_notification_channel_name">Chat bubbles</string>
    <string name="floaty_notification_running">%1$s is running</string>
</resources>
```

## Overlay survival

With `persistOnAppClose: true` the overlay keeps running after the user
swipes the app away or the system kills its process:

- The service owns the overlay engine and restarts sticky, so the
  overlay stays visible and responsive.
- `FloatyConnectionState.onConnectionChanged` tells the overlay the
  main app left, so it can show an offline state.
- Actions dispatched from the overlay are queued and sent in order when
  the app comes back.
- Service calls return their `fallback` value, or throw
  `FloatyProxyDisconnectedException`, instead of waiting for a timeout.
- When the app starts again it reconnects to the running overlay:
  queued actions flush, state syncs and service calls work again.

Without `persistOnAppClose` the overlay closes when the main app goes
away. See [messaging](messaging.md#connection-state) for the
connection API.

## Auto launch

With `autoLaunchOnBackground: true` the chathead shows by itself when
every activity of your app goes to the background, and closes when the
app returns to the foreground. Combine it with `persistOnAppClose` for
an overlay that appears when the user leaves and stays after the app is
killed.

```dart
const background = FloatyOptions(
  autoLaunchOnBackground: true,
  persistOnAppClose: true,
);
```

### Stay ready in the foreground

By default the service stops while the app is in the foreground, so an
app closed straight from the foreground, for example swiped away from
Recents, is ended before its chathead can show. With
`stayReadyInForeground: true` the service keeps running without a window
while the app is in the foreground:

- `Floaty.showWith` called while the app is in the foreground starts the
  service and shows nothing; the chathead shows when the app leaves.
- When the app returns, only the window closes. The service, its
  notification and the overlay engine stay.
- Swiping the app away from Recents leaves the process to the service,
  and the chathead shows.

The cost is the ongoing notification while the app is open, so the
option is off by default. Turn it on or off per `Floaty.showWith` call;
the value is saved with the configuration, so auto-launch and restore
keep it. It needs `autoLaunchOnBackground` and does nothing on iOS. The
example app's Auto-Launch page has a switch for it.

```dart
const ready = FloatyOptions(
  autoLaunchOnBackground: true,
  persistOnAppClose: true,
  stayReadyInForeground: true,
);
```

## Back while expanded

When the panel is expanded, Back pops the overlay's own navigator routes
first and collapses the panel when there is nothing left to pop. On
Android 13 and later this uses `OnBackInvokedCallback`, so predictive
back works.

## Rotation, foldables and multi-window

After a rotation, a foldable posture change or a multi-window resize, a
collapsed bubble goes back to its edge inside the new screen, and an
expanded row and panel are laid out again. A panel larger than the new
screen is shrunk so it never covers the bubble row. On API 30 and later
the screen size comes from the current window metrics, without
navigation bars and display cutouts.

## Dragging, springs and the close target

The bubble follows the finger, coasts after a fling and snaps to an edge
with spring physics. Dragging it onto the close target at the bottom of
the screen closes the overlay. Dragging a bubble that sits on a screen
edge does not trigger the system Back gesture.

Since 3.2.0 the springs come from a small built-in solver that keeps the
Origami tension, friction, bounciness and speed tuning of Facebook
Rebound, which the plugin used before. There is no Rebound dependency
any more.

## Debug inspector and logs

`debugMode: true` turns on a native inspector drawn on its own window
layer, which never takes touches:

- FPS counter measured with `Choreographer`.
- Spring velocity HUD for the bubble.
- State: expanded, captured and head count.
- Green bounds around each bubble and blue bounds around the panel.

The overlay can read the same data with `FloatyOverlay.getDebugInfo()`.

All native logs (logcat tag `FloatyDebug`) are off by default, so
release builds stay quiet. `debugMode: true` also turns on detailed
logs about the engine, the service, panel sizes and window changes.

## Engines

The plugin uses one `FlutterEngineGroup` per process. The overlay engine
starts while icons load, and a headless engine that starts first (a
push notification or a background isolate) does not keep the main app's
role once the app's UI engine attaches to an Activity. Settings saved by
earlier versions are still read after an upgrade.
