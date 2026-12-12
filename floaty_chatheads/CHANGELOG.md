# Changelog

## 4.1.0

Apps can now set the text TalkBack and VoiceOver read for the chathead,
for example to translate it. Nothing changes for apps that do not use it.

### Added

- `FloatyOptions.semantics` takes a `ChatHeadSemantics` with 13 optional
  strings: the bubble label, hint and badge text, the expand, collapse and
  close action names, the close target and panel labels, and five
  announcements. A field left `null` keeps the built-in English text.
- In `badge`, `{count}` is replaced with the badge number, for example
  `'{count} unread'`.
- `Floaty.addChatHead(id, label: ...)` gives an added bubble its own
  label, so TalkBack tells the bubbles apart (Android).
- iOS: the bubble now offers expand (or collapse) and close as VoiceOver
  actions, and VoiceOver's escape gesture collapses the open panel after
  the overlay has no route left to pop, like Back on Android.
- The Accessibility example uses custom text, and the multi-chathead
  example labels each bubble. See doc/theming.md, "Custom spoken text".
- `FloatyOptions.stayReadyInForeground` (Android): with
  `autoLaunchOnBackground`, the service keeps running without a window
  while the app is in the foreground. The chathead then also shows when
  the app is swiped away from Recents, and a `showWith` made while the
  app is in the foreground waits for the background. See doc/android.md,
  "Stay ready in the foreground".

### Fixed

- Android: TalkBack can now find the collapsed bubble. Before, the
  labeled bubble sat in a window Android hides from screen readers while
  collapsed, so TalkBack users could not reach the chathead at all.
- Android: the expand, collapse and close actions in TalkBack's actions
  menu now work. Before, they were listed but did nothing.
- Android: TalkBack speaks the close target's label when a dragged
  bubble snaps onto it.
- Example: tapping the mini player's bubble no longer toggles playback.

### Documentation

- The README has a banner, new demo recordings for Android and iOS, a
  five-step getting started guide and a Recipes section with complete
  snippets for common setups. The package page on pub.dev shows
  screenshots.

### Platform notes

- `closeTarget`, `panel`, `dragAnnouncement`, `closeTargetAnnouncement`
  and `panelHiddenAnnouncement` are Android only. On iOS, VoiceOver reads
  the panel's own Flutter content.
- The custom text is saved with the rest of the configuration, so
  auto-launch and restore after the app is closed keep it (Android).
- A show without `semantics` goes back to the built-in text.

### Tests

- Tests no longer leak channel handlers or ready announcements into the
  next test when CI runs them all in one isolate.

## 4.0.0

Breaking release: every API deprecated in 3.3.0 is removed, leaving a
smaller public API. Upgrade all four packages together. The steps are in
doc/migration.md, section "Migrating from 3.x to 4.0".

### Removed, with replacements

- `Floaty.show(...)` and `Floaty.toggle(...)` with named parameters. Use
  `Floaty.showWith(FloatyOptions(...))` and
  `Floaty.toggleWith(FloatyOptions(...))`; icon parameters move into
  `FloatyIconOptions`.
- `FloatyChatheads` is no longer exported:
  - `showChatHead` becomes `Floaty.showWith`, `closeChatHead` becomes
    `Floaty.close`, `expandChatHead` and `collapseChatHead` become
    `Floaty.expand` and `Floaty.collapse`, `shareData` becomes
    `Floaty.send`; `prewarm`, `isActive`, `addChatHead`,
    `removeChatHead`, `updateBadge`, `onData` and `onClosed` keep their
    names on `Floaty`.
  - `checkPermission`, `requestPermission`, `isIconAnimating`,
    `startIconAnimation` and `stopIconAnimation` move to `Floaty` with
    the same names.
  - `updateChatHeadIcon` becomes `Floaty.updateIcon`, with the same
    parameters.
  - `dispose` has no replacement: `Floaty.close` already stops the icon
    animation, and the internal close listener needs no cleanup.
- The option parameters of the `FloatyController` constructor
  (`entryPoint`, `entryPointLibrary`, `contentWidth`, `contentHeight`,
  `sizePreset`, `theme`, `flag`, `enableDrag`, `entranceAnimation`,
  `panelAnchor`, `autoLaunchOnBackground`, `persistOnAppClose`,
  `debugMode`, `assets`, `notification`, `snap`) and the getters with
  the same names. Use `FloatyController(options: FloatyOptions(...))`
  and `controller.options`.
- `FloatyControllerWidget`. Use a `FloatyController` owned by your
  `State` with a `ListenableBuilder`.
- `FloatyMessenger`. Use `Floaty.send` and `Floaty.onData` (and
  `FloatyOverlay.shareData` and `FloatyOverlay.onData` in the overlay),
  or the Kits for typed messages.
- `FloatyDataBuilder`. Use a `StreamBuilder` on `Floaty.onData`, or
  `FloatyHostKit.onStateChanged` for shared state.
- `FloatyOverlayBuilder`. Use `FloatyOverlayScope`, or `FloatyScope`
  with `FloatyOverlayApp.runScoped`.
- `FloatyPermissionGate.checkInterval`. Remove the argument; the gate
  re-checks once a second and on resume.
- The main-barrel `renderWidgetToImage`, `renderWidgetToPngByteData`,
  `renderWidgetToRgbaByteData` and `renderWidgetToBytes`. Use
  `FloatyWidgetRenderer.toImage`, `toPngByteData`, `toRgbaByteData` and
  `toPngBytes` from `package:floaty_chatheads/advanced.dart`.
- The main-barrel `testImageEncoder`. Use
  `FloatyWidgetRenderer.testImageEncoder` from
  `package:floaty_chatheads/testing.dart`.
- `FloatyMiniPlayer`, `FloatyNotificationCard` and
  `FloatyNotificationAction` move, unchanged, to the new
  `floaty_chatheads_widgets` package.

### Changed

- A second live `FloatyStateChannel`, `FloatyActionRouter`,
  `FloatyProxyHost` or `FloatyProxyClient` on the same side, or one
  created next to a Kit, now throws a `StateError` in every build mode.
  It used to replace the first instance silently, with only a debug-mode
  log. Dispose the old instance first. A Kit that hits a taken prefix
  releases the parts it already created before it throws, so nothing
  stays registered.
- New `Floaty.checkPermission`, `Floaty.requestPermission`,
  `Floaty.updateIcon`, `Floaty.isIconAnimating`,
  `Floaty.startIconAnimation` and `Floaty.stopIconAnimation`.
- The main barrel exports 43 names, down from 56.
- The example app uses `floaty_chatheads_widgets` for its mini player
  and notification overlays.

## 3.3.0

A smaller API to learn, plus internal cleanup. Nothing is removed and
existing code keeps compiling; deprecated APIs go away in 4.0.0. Upgrade
all four packages together. The steps are in doc/migration.md.

- New `FloatyOptions` and `FloatyIconOptions`: every show option as one
  `const` value with `copyWith`. `Floaty.showWith(options)` and
  `Floaty.toggleWith(options)` take it, and `FloatyController` accepts
  `options:`.
- `Floaty.addChatHead` and `Floaty.removeChatHead` join the other
  `Floaty` calls.
- New `FloatyBubble` and a `bubble:` parameter on `FloatyOverlayApp.run`
  and `runScoped`. On iOS the collapsed chathead is the overlay's own
  view at bubble size; with `bubble:` the overlay draws that widget there
  instead of squeezing the panel into it. The panel stays mounted while
  the bubble shows, so its state survives a collapse. `FloatySimplePanel`
  uses the same switch.
- New `FloatyWidgetRenderer` in `advanced.dart` and `testing.dart` for
  rendering widgets to images.
- Deprecated, for removal in 4.0.0:
  - `Floaty.show` and `Floaty.toggle` with named parameters; use
    `showWith` and `toggleWith`.
  - The `FloatyChatheads` calls that `Floaty` covers (`showChatHead`,
    `closeChatHead`, `prewarm`, `isActive`, `addChatHead`,
    `removeChatHead`, `updateBadge`, `expandChatHead`,
    `collapseChatHead`, `shareData`, `onData`, `onClosed`).
  - The option parameters and getters of `FloatyController`; use
    `options`.
  - `FloatyMessenger`, `FloatyDataBuilder`, `FloatyOverlayBuilder` and
    `FloatyControllerWidget`. Messages go through `Floaty.send` and
    `Floaty.onData`, the Kits, or `FloatyProxyStream`.
  - `FloatyPermissionGate.checkInterval`.
  - The main-barrel `renderWidgetTo*` helpers and `testImageEncoder`;
    use `FloatyWidgetRenderer`.
  - `FloatyMiniPlayer`, `FloatyNotificationCard` and
    `FloatyNotificationAction`, which move to a separate package.
- The overlay's Pigeon API now comes from one schema shared by all
  packages, and `getOverlayPosition` is typed end to end.
- The package README is shorter; options, overlay, messaging, theming,
  Android, iOS, testing and migration have their own pages under doc/.
- Android and iOS details are in `floaty_chatheads_android` 3.3.0 and
  `floaty_chatheads_ios` 3.3.0.
- The minimum is Flutter 3.47 and Dart 3.13. Material widgets come from
  the material_ui package, which replaces the deprecated
  `package:flutter/material.dart`.

## 3.2.0

Platform robustness release. No API changes; upgrade all four packages
together.

- The bubble and the expanded panel stay on screen through rotation,
  foldable and multi-window resizes, on Android and on iOS 16 and later.
  A collapsed bubble returns to its edge, and an expanded panel that no
  longer fits is shrunk instead of covering the bubble.
- Back while the panel is expanded on Android pops the overlay's own
  routes first and collapses the panel when there is nothing left to
  pop. It works with predictive back on Android 13 and later.
- On Android a headless engine that starts first, such as a push
  notification or background isolate, no longer keeps the main app's
  role once the app's UI engine attaches to an Activity.
- On iOS the overlay uses the host app's own scene and its safe area, a
  position saved with `persistPosition` is checked against the current
  screen, and the overlay closes cleanly when its scene disconnects.
- `FloatyOverlay.resizeContent` accepts the same values as
  `ContentSizePreset` on both platforms: -2 is half of the screen, and 0
  or less fills it. On iOS these values used to give a broken panel size.
- Android and iOS details are in `floaty_chatheads_android` 3.2.0 and
  `floaty_chatheads_ios` 3.2.0.
- The minimum is Flutter 3.47 and Dart 3.13. Material widgets come from
  the material_ui package, which replaces the deprecated
  `package:flutter/material.dart`.

## 3.1.0

Latency and performance release. No breaking API changes; all four
packages must be on 3.1.0 together because the message wire format
changed. Numbers below are medians from `doc/benchmarks.md`.

### Faster

- Messages between the app and the overlay use `StandardMessageCodec` and
  are forwarded natively as raw bytes instead of being decoded and
  re-encoded as JSON, and handlers no longer echo every message back. A
  100 KB round trip drops from 9.9 ms to about 2 ms on Android and from
  4.1 ms to 0.5 ms on iOS.
- Expanding the panel no longer waits a fixed 200 ms on Android (234 ms to
  24 ms), and iOS reports expand and collapse as soon as the state changes
  (330 ms to 14 ms).
- `showChatHead` returns as soon as a new overlay announces it is
  listening, instead of polling, and starts the overlay engine while
  widget icons render. The overlay repeats the announcement until the
  main app acknowledges it, so it is never lost while the native relay is
  still being attached. On Android a show takes about 28 ms instead of
  42 to 46 ms, and the first show of a session 76 ms instead of 92 ms.
- Concurrent `showChatHead` calls share one show instead of racing.
- Widget icons render in parallel.
- `FloatyScope.messages` keeps the last 200 messages instead of growing
  without limit.

### New, opt-in

- `Floaty.prewarm` and `FloatyChatheads.prewarm` start the overlay engine
  ahead of time. A prewarmed show takes about 11 ms on Android and about
  20 ms on iOS, where a normal show takes about 350 ms.
- `keepEngineWarm` on `showChatHead`, `Floaty.show` and `Floaty.toggle`
  keeps the engine alive after close, so showing again is instant.
- `iconAnimationLoop` on the same calls (and `loop` on
  `AnimatedWidgetIcon`) renders one animation cycle once and lets the
  Android bubble repeat it, so no frames cross the channel while it
  runs.

### Behaviour changes

- Doubles stay doubles (`2.0` used to arrive as `2`), maps with
  non-`String` keys keep their keys, and `Uint8List` can be sent
  directly. Maps with `String` keys still arrive as `Map<String, dynamic>`.
- `FloatyScope.messages` is capped at 200 entries.

### Tooling

- The minimum is Flutter 3.47 and Dart 3.13. Material widgets come from
  the material_ui package, which replaces the deprecated
  `package:flutter/material.dart`.
- The benchmark measures prewarmed shows and looped icons.

## 3.0.1

Bug-fix release. No public API changes, but the minimum is now Flutter
3.47 and Dart 3.13 (see Tooling). Measured on an Android API 24
emulator (profile) and an iPhone 18 Pro simulator (debug); see
`doc/benchmarks.md`.

### Fixes

- An animated icon now stops as soon as the overlay closes from the native
  side (drag to close, `FloatyOverlay.closeOverlay`), even when nothing
  listens to `onClosed`. In 3.0.0 it kept rendering and sending about 24
  frames per second for the rest of the session.
- `Floaty.send` no longer hangs forever when the overlay closes while it
  handles the message. Both native relays now always answer.
- Internal messages for a handler that was disposed are dropped instead of
  showing up on `Floaty.onData` and `FloatyOverlay.onData`.
- Disposing a `FloatyStateChannel`, `FloatyActionRouter`,
  `FloatyProxyHost` or `FloatyProxyClient` removes only its own handler,
  so a newer instance on the same channel keeps working. Creating a second
  instance logs a debug warning, since only one receives messages.
- Proxy request ids are unique across `FloatyProxyClient` instances, so a
  reply can never complete another client's call. A failed send now fails
  the call at once instead of after the timeout.
- `FloatyController` follows native closes in `isActive` (so `toggle`
  shows again after a drag to close), no longer clears every `onClosed`
  listener in the app on `dispose`, and defaults to the `card` size like
  `Floaty.show`. `FloatyControllerWidget` closes the chathead when it is
  unmounted, as documented.
- Overlay actions queued while the main app is away leave the queue only
  once they are sent; a failed send keeps them for the next reconnect.
- `FloatyPermissionGate` runs one check at a time, polls only while the
  app is in the foreground, and calls `onPermissionDenied` once.
- `FloatySimplePanel` draws a round bubble with the first letter of its
  title when laid out smaller than 120 points, as in the collapsed iOS
  bubble, instead of overflowing.
- Android and iOS fixes ship in `floaty_chatheads_android` 3.0.1 and
  `floaty_chatheads_ios` 3.0.1; see their changelogs.

### Tooling

- The minimum is now Flutter 3.47 and Dart 3.13. Material widgets now come
  from the material_ui package, which replaces the deprecated
  `package:flutter/material.dart`.
- Pigeon 30.0.4 and very_good_analysis 11.1.0.
- New profile-mode latency benchmark in
  `example/integration_test/perf_test.dart`.
- The example app uses flutter_map 8.4 and geolocator 14.2.

## 3.0.0

> **Breaking release.** Minimum Flutter 3.44 / Dart 3.12, iOS 15, Android
> API 24. Built-in Kotlin end to end. See the migration notes at the end.

### Simpler integration

- **`Floaty` is now the single entry point.** `Floaty.show` / `Floaty.toggle`
  handle the overlay permission and expose every option the plugin
  supports (panel size and anchor, theming, snapping, widget and animated
  icons, notification text, `autoLaunchOnBackground`, `persistOnAppClose`,
  `debugMode`). `Floaty.expand`, `Floaty.collapse`, `Floaty.updateBadge`,
  `Floaty.onClosed` and `Floaty.ensurePermission` were added.
- **`FloatyLauncher` removed.** Replace `FloatyLauncher.show(sizePreset: x)`
  with `Floaty.show(size: x)`; every other parameter keeps its name.
  `FloatyController` now routes through `Floaty` and gained
  `autoLaunchOnBackground`, `persistOnAppClose` and `entryPointLibrary`.
- **Entry point in any file.** New `entryPointLibrary` parameter
  (`'package:my_app/overlay.dart'`) lets the overlay entry point live
  outside `main.dart`. Previously only root-library functions resolved.
- Passing `contentWidth` / `contentHeight` to `Floaty.show` now takes
  precedence over the `size` preset instead of being ignored.

### Reliability

- **`show()` returns once the overlay is listening.** The main app pings
  the overlay after the native window is up, so data sent right after
  `await Floaty.show()` is delivered. A broken entry point (wrong name,
  wrong library, missing `@pragma('vm:entry-point')` in release, or no
  `FloatyOverlay.setUp()` call) no longer shows a blank overlay and
  reports success: the overlay is closed and
  `FloatyOverlayNotReadyException` is thrown after `readyTimeout`
  (10 seconds by default, `Duration.zero` disables the check).
- Raw messages that reach either isolate before anything listens to
  `onData` are kept and delivered to the first listener.
- `FloatyChatheads.dispose` and `FloatyOverlay.dispose` remove only their
  own handlers. They used to wipe every handler on the shared channel,
  silently disconnecting a live `FloatyHostKit`, `FloatyProxyStream` or
  connection tracking (for example when a `FloatyControllerWidget`
  unmounted).
- iOS: `Floaty.send()` and every Kit call no longer hang forever when no
  overlay is showing, and showing the chathead no longer fires a false
  `onClosed` event.

### Performance

- Showing the chathead again while it is visible reuses the overlay
  engine when the entry point is unchanged instead of cold-starting a
  new one (Android and iOS).
- Animated icons: Android renders frames into reused buffers with a
  shadow blurred once, drops frames that arrive while one is still
  rendering, and no longer races two frames on one bitmap. iOS no longer
  renders or transfers icon frames at all, since its bubble is a Flutter
  view.
- Android: the built-in bubble icon is decoded once at its native size
  instead of on every redraw; close-target assets decode at native size.
- Android: the touch tracker window is only moved when its position
  changes, removing a WindowManager call on nearly every frame at the end
  of each settle animation.
- Android: debug mode no longer leaks the overlay view tree after close.

### Native fixes

- Android 12+: the collapsed bubble now draws at full opacity. Android
  caps an untouchable overlay window at 80 percent opacity, which let the
  app or wallpaper show through the bubble. The collapsed bubble stack now
  lives in its own small touchable window that follows it.
- Android 10+: dragging a bubble that sits on a screen edge no longer
  triggers the system Back gesture.
- Android 13+: `POST_NOTIFICATIONS` is declared and requested, so the
  foreground-service notification actually appears.
- Android: `NotificationConfig.visibility` is honored; the notification
  channel name and "is running" text are localizable string resources
  consumers can override; the foreground service declares its type
  explicitly on Android 14+.
- Android: `showChatHead` no longer reports success while doing nothing
  when no Activity is attached, and the overlay engine restore after
  process death no longer hijacks the main app's plugin instance.
- Android: unused `WAKE_LOCK` permission and a 300-line unused color
  resource file no longer merge into consumer apps; consumer ProGuard
  rules ship with the plugin.
- iOS: the overlay engine now registers the app's plugins, so
  `shared_preferences`, `path_provider` and friends work inside the
  overlay isolate.

### API shape

- Public classes that were never meant to be extended are now `final`:
  `AnimatedWidgetIcon`, `StreamKey`, `ActionKey`, `ChatHeadDragEvent`,
  `OverlayColorPalette`, `FloatyScopeData`, `FloatySimplePanel`,
  `FloatyMiniPlayer`, `FloatyNotificationCard`, `FloatyNotificationAction`,
  `FakeOverlayDataSource`, and the concrete `FloatyProxyTimeoutException`,
  `FloatyProxyDisconnectedException` and `FloatyProxyErrorException`.
  Constructing them is unchanged. `FloatyAction`, `FloatyProxyException`
  and `FakeFloatyPlatform` stay open for subclassing.
- `FloatyOverlay` no longer implements the generated
  `FloatyOverlayFlutterApi`. Code that only calls its static members is
  unaffected.
- `FloatyProxyClient.call` now waits for the request to be sent, so a
  send failure reaches the caller as a failed Future instead of being
  dropped.

### Toolchain

- Flutter 3.44+ / Dart 3.12+; Pigeon 29.0.11; very_good_analysis 11.
- Android: AGP 9.5, built-in Kotlin (no Kotlin Gradle Plugin applied),
  Java 17, compileSdk 36, androidx.core 1.18, Material 1.14. androidx.core
  stays on 1.18 because 1.19 forces apps onto compileSdk 37, above the
  Flutter default of 36.
- Example app: Gradle 9.8.2, Kotlin 2.4.21, and current releases of
  flutter_map, geolocator, latlong2 and shared_preferences.
- iOS: deployment target 15.0 (Flutter 3.47 minimum), SwiftPM package
  declares the `FlutterFramework` dependency per the current template.

### Migration from 2.x

1. Bump your app to Flutter 3.44+ and iOS 15.
2. `FloatyLauncher.show(...)` becomes `Floaty.show(...)` (rename
   `sizePreset:` to `size:`). `FloatyLauncher.toggle` becomes
   `Floaty.toggle`.
3. If your overlay entry point is not in `main.dart`, pass
   `entryPointLibrary: 'package:<your_app>/<file>.dart'`.
4. Remove any `<uses-permission>` lines you added for this plugin: the
   plugin manifest declares them all.
5. Overlay entry points must call `FloatyOverlay.setUp()`.
   `FloatyOverlayApp.run` already does. If yours deliberately does not,
   pass `readyTimeout: Duration.zero` to `Floaty.show`.
6. Classes you extended or implemented that are now `final` (see API
   shape) must be wrapped or composed instead.

## 2.1.0

### New: `PanelAnchor`

- **feat**: new `PanelAnchor` enum (`below` / `above` / `auto`) on
  `ChatHeadConfig.panelAnchor` controls where the expanded content panel
  opens relative to the bubble. The panel is always clamped to the screen
  bounds; `auto` picks below when there is room, otherwise above.

### Behavior change (non-breaking API)

- The content panel now opens **below the bubble by default**. Previously
  the panel rendered from the top of the screen with the bubble row
  overlapping its top edge (Android) or grew down-right from the bubble's
  corner (iOS). Full-screen panels are unaffected (clamping keeps them at
  the top). Overlays that reserved top padding for the bubble row on
  card-sized panels should remove it.
- `FloatyChatheads.showChatHead`, `FloatyLauncher.show`/`toggle`, and
  `FloatyController` accept the new `panelAnchor` parameter.

- **fix**: calling `FloatyOverlay.getOverlayPosition()` from the overlay
  isolate crashed with a decode error because the overlay isolate's Pigeon codec
  assigns different type tags than the platform contract serving the same
  channels. Shared overlay channels now use only standard-codec payloads
  (`getOverlayPosition` returns a map, `updateFlag` takes the enum index).

### Chores

- Example app migrated to AGP 9.2 / Gradle 9.4.1. The
  `android.builtInKotlin` / `android.newDsl` opt-outs remain, since Flutter
  3.44's Gradle tooling still applies KGP to plugin projects and does
  not support AGP 9's new DSL yet.
- Pigeon regenerated with 26.3.x.

## 2.0.0

> **2.0 is a breaking release.** It modernizes the toolchain, simplifies
> the public surface, and adds compile-time type safety to action and
> stream routing. See the migration notes at the end of this entry.

### New: minimal happy-path API

Two new additions bring the simplest setup down to a top-level
entry point and one method call:

- **`Floaty`**: a static facade that wraps the most common
  workflow (check permission, then request if needed, then show with
  sensible defaults). One-liners for `show`, `close`, `toggle`, `isActive`,
  `send`, `onData`. Drops down to [FloatyLauncher] / [FloatyChatheads]
  for power users.
- **`FloatySimplePanel`**: a pre-built styled Material card for
  overlay content, with optional title and a built-in close button
  wired to [FloatyOverlay.closeOverlay]. Eliminates the
  Card/Material/Padding boilerplate for the common case.

See the README "Hello World" section for the full 30-second setup.

### Toolchain & platform floors (BREAKING)

- Dart SDK floor raised to `^3.0.0` (was `^3.4.0`). This is the minimum
  that supports `final class`, `sealed class`, records, and the
  pattern matching used by the typed `ActionKey` / `StreamKey` API.
- Flutter floor raised to `>=3.10.0` (was `>=3.22.0`) to pair with
  Dart 3.0.

Picked as the **bare minimum that the library code actually
requires**. Anyone on Flutter 3.10+ (released May 2023) can consume
the plugin.

Trade-offs deliberately taken to keep the floor low:

- The two pre-built widgets (`FloatyMiniPlayer`,
  `FloatyNotificationCard`) use `Color.withOpacity(x)` rather than
  the newer `Color.withValues(alpha: x)` (introduced in Flutter
  3.27). `withOpacity` is deprecated on Flutter 3.27+ but still
  functional. A file-level `// ignore_for_file: deprecated_member_use`
  in each widget suppresses the lint.
- The Android plugin keeps applying `id "kotlin-android"`
  explicitly with the legacy `android { kotlinOptions {} }` block.
  On Flutter 3.44+ this triggers the
  "Future versions of Flutter will fail to build if your app uses
  plugins that apply KGP" warning. Migrating to Built-in Kotlin
  would lock out the Flutter 3.10 to 3.43 install base, so the warning
  is accepted for now.
- Android `minSdk` raised to **24** (was 23). Android 7.0 (Nougat) is now the
  oldest supported OS. `compileSdk` bumped to 35 (Android 15). Plugin
  Java target raised to 11 (was 1.8) to match the example app.
- iOS deployment target raised to **14.0** (was 13.0) in both
  `Package.swift` and the CocoaPods podspec.
- CI matrix bumped to Flutter `3.44.0` across all four workflows.

### Typed action and stream keys (BREAKING)

- New `ActionKey<A extends FloatyAction>` colocates the action `type`
  string with its `fromJson`, removing the chance of mismatched pairs.
- New `StreamKey<T>` colocates a stream `name` with both `toJson` and
  `fromJson`, used by both producer and consumer.
- `FloatyActionRouter.on` and `FloatyActionRouter.off` (and the matching
  delegate methods on `FloatyHostKit` / `FloatyOverlayKit`) now take a
  key instead of separate `String type` + `fromJson` arguments.
- `FloatyProxyStream(...)` and `FloatyProxyStream.overlay(...)` now take
  a single `StreamKey<T>` instead of `name` + `toJson` / `fromJson`
  named parameters.

  Migration:

  ```diff
  +static const navigateKey = ActionKey<NavigateAction>(
  +  'navigate', NavigateAction.fromJson);
  -router.on<NavigateAction>(
  -  'navigate',
  -  fromJson: NavigateAction.fromJson,
  -  handler: (a) => map.move(a.target),
  -);
  +router.on(navigateKey, (a) => map.move(a.target));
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

### Slimmer public surface (BREAKING)

- The main barrel (`package:floaty_chatheads/floaty_chatheads.dart`)
  no longer exports the low-level primitives `FloatyActionRouter`,
  `FloatyStateChannel`, `FloatyProxyHost`, or `FloatyProxyClient`.
- A new opt-in barrel
  `package:floaty_chatheads/advanced.dart` exposes them for callers
  that need direct access (most apps should use `FloatyHostKit` /
  `FloatyOverlayKit` from the main barrel instead).

  Migration: add `import 'package:floaty_chatheads/advanced.dart';`
  alongside the existing main-barrel import in files that instantiate
  the primitives directly.

### De-duplication & documentation (Phase B)

- `FloatyChannels` constant in `floaty_chatheads_platform_interface`
  is now the single source of truth for the messenger channel name
  (`ni.devotion.floaty_head/messenger`). The Dart channel
  implementation references it instead of hard-coding the string.
- New `ChatHeadConfigResolver` in `floaty_chatheads_platform_interface`
  removes ~30 lines of duplicated default-value resolution between the
  Android and iOS Dart shims.
- Documented iOS-only behavior on `ChatHeadAssets` and
  `FloatyChatheadsIOS`: icon-source overrides, secondary chathead
  icons, and notification description are intentionally not forwarded
  to the Swift side because the iOS chathead renders as a Flutter
  view. Wiring them through would silently send data into a void.

## 1.5.0

### Widget-Based Icons

- **Any Flutter widget as the chathead icon.** Pass `iconWidget` to
  `showChatHead()` and the widget is rendered to a PNG image via an
  offscreen pipeline (separate `RenderView` / `PipelineOwner` /
  `BuildOwner`, so it does not block the main widget tree).

  ```dart
  await FloatyChatheads.showChatHead(
    entryPoint: 'overlayMain',
    iconWidget: const CircleAvatar(child: Text('JD')),
  );
  ```

- **Animated widget icons.** Pass `iconBuilder` (receives a 0.0 to 1.0
  animation value) and set `animateIcon: true`. Frames are rendered at
  configurable FPS and pushed to the native layer as raw RGBA bytes.
  Control playback with `startIconAnimation()` / `stopIconAnimation()`.

  ```dart
  await FloatyChatheads.showChatHead(
    entryPoint: 'overlayMain',
    iconBuilder: (v) => Transform.rotate(
      angle: v * 2 * 3.14159,
      child: const Icon(Icons.sync, size: 50),
    ),
    animateIcon: true,
  );
  ```

- **Widget-based close icons.** `closeIconWidget` and
  `closeBackgroundWidget` let you replace the default close target
  with any Flutter widget. On Android, widget-rendered close icons
  are scaled to the full close-target size (64 dp) instead of the
  small 28 dp default.
- **New parameters on `showChatHead()`**: `iconWidget`, `iconBuilder`,
  `closeIconWidget`, `closeBackgroundWidget`, `animateIcon`,
  `iconAnimationFps`, `iconSize`, `iconPixelRatio`,
  `iconAnimationDuration`.
- **`addChatHead()` now accepts `iconWidget`.** Additional bubbles
  can also use widget-based icons.
- **New public API**: `AnimatedWidgetIcon`, `widgetToIconSource()`,
  `renderWidgetToImage()`, `renderWidgetToBytes()`,
  `renderWidgetToRgbaByteData()`, `renderWidgetToPngByteData()`,
  `updateChatHeadIcon()`, `isIconAnimating`, `startIconAnimation()`,
  `stopIconAnimation()`.

### Performance

- **Android: Eliminated bitmap allocations in `onDraw()` (ChatHead).**
  The circular-crop + shadow pipeline ran on every frame (~240
  allocations/second during 60 fps drag). Processed bitmaps are now
  cached and only recomputed when the source icon reference changes.
- **Android: Cached close-target resource bitmap (Close).**
  `BitmapFactory.decodeResource()` was called on every spring animation
  frame. The source bitmap is now decoded once at construction and
  scaled from cache.
- **Dart: Optimised `updateShouldNotify` in `FloatyScope` and
  `FloatyOverlayScope`.** Changed from unconditional `true` to
  `!identical()` identity checks, avoiding unnecessary widget rebuilds
  when the data object has not changed.
- **Dart: Parallelised independent dispose futures with
  `Future.wait`.** Sequential awaits in `FloatyMessenger`, both Kit
  classes, `FloatyOverlayScope`, and `FakeOverlayDataSource` now run
  concurrently.

### Robustness

- **Dart: Added `mounted` guards to all stream listeners in
  `FloatyScope`.** Prevents `setState`-after-dispose crashes if a
  stream event fires between unmount and subscription cancellation.
- **Android: Fixed potential `velocityTracker!!` crash (ChatHeads).**
  Replaced force-unwrap with safe `?: return` to guard against null
  velocity tracker on `ACTION_UP`.
- **Android: Added `@Volatile` to thread-shared bitmap properties
  (OverlayConfig).** Icon bitmaps written from `Dispatchers.IO` are
  now guaranteed visible to the main-thread `onDraw()`.
- **Android: Replaced `getString()!!` with safe defaults
  (ConfigPersistence).** `SharedPreferences.getString()` can return
  `null` even with a non-null default on some OEM ROMs; three
  restore calls now use `?: "DEFAULT"` fallbacks.

### Code Quality

- **Dart: Replaced `unawaited()` antipattern with proper
  `async`/`await`.** All non-widget dispose methods
  (`FloatyActionRouter`, `FloatyStateChannel`, `FloatyMessenger`,
  `FloatyProxyStream`, `FloatyHostKit`, `FloatyOverlayKit`,
  `FakeOverlayDataSource`) now return `Future<void>` and properly
  await their cleanup futures. Reduced from 25 scattered `unawaited()`
  calls to 9 at unavoidable sync framework boundaries
  (`State.dispose()`, constructors, lifecycle callbacks).
- **Android: Removed dead `getRunningServiceInfo()` (ChatHeads) and
  unused `registrar` property (iOS plugin).**
- **iOS: Extracted channel name constant and changed `bubbleSize` to
  `let`.**

### Bug Fixes

- **Fixed icon animation not stopping on native close.** When the
  chathead was dismissed via the drag-to-close gesture, the animation
  timer continued running. The `onClosed` handler now calls
  `stopIconAnimation()` automatically.

### Dependencies

- Bumped `floaty_chatheads_platform_interface` to `^1.0.5`.
- Bumped `floaty_chatheads_android` to `^1.1.0`.
- Bumped `floaty_chatheads_ios` to `^1.1.6`.

## 1.4.0+1

### Metadata

- Upgraded package version for meta to 1.18.
- Upgraded package version for pigeon to 26.3.3

## 1.4.0

### Enhancements

- **Added `autoLaunchOnBackground` parameter.** When `true`, the
  chathead is automatically shown when the app moves to the background
  and dismissed when the app returns to the foreground. Useful for
  music players, call UIs, or any overlay that should appear while the
  user is in another app. (Android only.)
- **Added `persistOnAppClose` parameter.** When `true`, the foreground
  service uses `START_STICKY` and persists its configuration so the
  overlay survives app death and is recreated by the system. When
  `false` (the default), the service uses `START_NOT_STICKY` and
  stops itself when the main app disconnects. (Android only.)
- **New example**: Auto-Launch & Persist, which demonstrates both parameters
  with toggle switches and step-by-step instructions.

### Performance

- **Android: Migrated native plugin to Kotlin Coroutines.** Icon loading
  and all async operations now use structured concurrency with
  `Dispatchers.IO`, eliminating main-thread blocking.
- **iOS: Migrated native plugin to Swift Concurrency (`@MainActor`).**
  Compile-time main-actor isolation replaces runtime GCD dispatch.

### Bug Fixes

- **Fixed chathead freeze on both platforms.**
  - Android: `showChatHead` and `addChatHead` are now async Pigeon
    methods. The Dart `Future` resolves only after the overlay window
    is fully created, preventing the half-initialized state caused by
    the coroutine race condition.
  - iOS: The `@MainActor` gesture handler was routing through the
    actor executor instead of firing synchronously. Now uses
    `nonisolated` + `MainActor.assumeIsolated` for zero-overhead drag.

### Dependencies

- Bumped `floaty_chatheads_platform_interface` to `^1.0.4`.
- Bumped `floaty_chatheads_android` to `^1.0.7`.
- Bumped `floaty_chatheads_ios` to `^1.1.5`.

## 1.3.2

### Bug Fixes

- **`FloatyProxyStream` now throws `StateError` on duplicate names.**
  Creating a second stream with the same `name` without disposing the
  first previously caused silent overwrites and broken dispose
  semantics. A clear error message now guides the developer.

### Tests

- Added duplicate-name guard tests for `FloatyProxyStream`.
- Added 3 message-buffering tests for `FloatyChannel` (replay on
  handler registration, max-pending overflow, no buffering for
  previously-removed handlers). `floaty_channel.dart` is now at
  100% line coverage.

## 1.3.1

### Enhancements

- **Added `FloatyProxyStream<T>`.** A typed, reactive, unidirectional
  stream that pushes values from the main app to the overlay. The
  overlay subscribes once and receives automatic updates, which is useful for
  GPS coordinates, sensor data, or any high-frequency state.

### Tests

- Added 9 tests for `FloatyProxyStream`.

## 1.3.0

### Enhancements

- **Added `FloatyChatheads.onClosed` stream.** A broadcast stream that
  emits the chathead ID when the overlay is closed by the native
  drag-to-close gesture or from the overlay itself. This lets the main
  app update its UI state without polling `isActive()`.
- **Added `NotificationConfig.description`.** Custom body text for the
  Android foreground-service notification. When set, the notification
  displays a separate title and body instead of the default
  `"<title> is running"` format.
- **Added `FloatyChannel` message buffering for reconnection
  reliability.** System messages arriving before their handler is
  registered are now buffered (up to 200 per prefix) and replayed in
  order when the handler attaches. A `_everRegistered` set ensures
  messages for intentionally-removed handlers still flow to the raw
  stream.
- **New examples**: Grouping, Move Tracking, Notification Actions,
  Resizable Panel, and **Todo Survival** examples added to the gallery
  app. The Todo Survival example demonstrates add / toggle / remove
  actions, optimistic local updates, proxy fallback, and full
  queue-flush reliability after app death.

### Bug Fixes

- **Fixed queued actions lost on reconnection.** When the main app
  restarted, the overlay flushed its action queue before the Dart side
  had registered channel handlers, silently dropping every message.
  `FloatyChannel` now buffers system messages for not-yet-registered
  prefixes and replays them in order when `registerHandler()` is called.
  Bumped `floaty_chatheads_android` to `^1.0.5`.
- **Fixed counter survival replaying all queued increments as a single
  value.** Buffered actions are now stored as individual objects and
  replayed one-by-one with per-action log entries.
- **Fixed chathead close crash when GPS is streaming (Android).** The
  overlay `FlutterView` was removed from its parent while the engine
  was still processing GPS data, causing an orphaned rendering window.
  Bumped `floaty_chatheads_android` to `^1.0.5`.
- **Fixed foreground service persisting after chathead close
  (Android).** The service teardown now completes before the overlay
  engine is destroyed. Bumped `floaty_chatheads_android` to `^1.0.5`.
- **Fixed example UI state not updating on drag-to-close.** All
  example screens now listen to `FloatyChatheads.onClosed` to
  update `_chatheadActive` when the chathead is dismissed via the
  native close gesture.

## 1.2.3

### Bug Fixes

- **Fixed overlay to main app communication broken on Android.** The
  overlay `FlutterEngine` auto-registers all plugins, which overwrote
  the shared `activeInstance` in `FloatyChatheadsPlugin` with the
  overlay's instance. Messages sent from the overlay via `shareData()`
  looped back to the overlay instead of reaching the main app's
  `onData` stream. This affected all examples using raw
  `FloatyOverlay.shareData` / `FloatyChatheads.onData` communication
  (basic chathead, messenger, mini player, etc.). Bumped
  `floaty_chatheads_android` to `^1.0.4`.

### Metadata

- Added `example/example.md` for the pub.dev example tab.

## 1.2.2

### Enhancements

- **Upgraded Pigeon to 26.2.3.** Regenerated overlay Pigeon bindings
  across all platform packages. No API surface changes.
- **Updated Android demo GIF** in the media folder.

### Bug Fixes

- **Fixed survival overlay counter adding +1 on every reconnection.**
  The overlay's manual re-dispatch logic fired even though the
  framework's automatic queue flush already delivered the queued
  actions, causing every increment to be applied twice. Removed the
  redundant re-dispatch; the queue flush is reliable on its own.
- **Fixed counter race condition on app restart.** Queued actions
  arriving via auto-flush before `SharedPreferences` restore could
  increment from zero instead of the persisted value. Increment
  actions are now buffered until the counter is restored.

## 1.2.1

### Enhancements

- **Debug logs are now optional and silent by default (Android).** All
  native logcat output from the plugin is gated behind `debugMode`. Set
  `debugMode: true` in `showChatHead()` to enable verbose logging during
  development; production builds produce zero log noise.

### Bug Fixes

- **Fixed content panel rendering fullscreen on subsequent launches
  (Android).** When the foreground service had not started yet,
  `showChatHead()` only saved the entry point to SharedPreferences,
  omitting content dimensions. On service startup, `restoreConfig()`
  then overwrote the in-memory values with `null`, causing the panel to
  fall back to `MATCH_PARENT`. The plugin now persists the full config
  and the service guards against overwriting values that the plugin
  already set.
- Fixed content panel dimensions leaking between chathead sessions on
  Android. Switching from a larger overlay (e.g. 300x400) to a smaller
  one (e.g. 220x220) no longer inherits the previous session's size.
- Fixed missing touch interaction on the content panel after switching
  between chathead sessions. The plugin now explicitly recreates the
  overlay window with fresh dimensions instead of relying on
  `onStartCommand()`, which could skip recreation when a stale window
  from a `START_STICKY` restart was still present.
- Fixed iOS content size not resetting between sessions. Dimensions
  now default to 300x400 before applying the new config.

## 1.2.0

### Higher-Level Convenience Widgets

- Added `FloatyDataBuilder<T>`, a reactive builder for the **main app side**
  that subscribes to `FloatyChatheads.onData`, reduces incoming messages into
  typed state via a `T Function(T current, Object? raw)` reducer, and rebuilds
  automatically. Eliminates manual `StreamSubscription`, `setState`, and
  `dispose` boilerplate.

- Added `FloatyOverlayBuilder<T>`, a zero-boilerplate builder for the
  **overlay side** that handles `FloatyOverlay.setUp()`, stream subscriptions,
  `mounted` guards, and `FloatyOverlay.dispose()` automatically. Supports
  `onData` reducer, optional `onTapped` reducer, and `onInit` callback.
  Turns overlay widgets into `StatelessWidget` declarations.

- Added `FloatyOverlayApp.runScoped()`, a variant of `run()` that wraps the
  child in `FloatyScope`, so `FloatyScope.of(context)` works everywhere
  inside the overlay without manual wiring.

- Added `builder` parameter to `FloatyControllerWidget`. It accepts a
  `Widget Function(BuildContext, FloatyController)` callback with reactive
  re-rendering via `ListenableBuilder`. The `child` parameter is now optional
  when `builder` is provided.

### Grouped Configuration Objects

- Added `ChatHeadAssets`, which groups chathead icon, close icon, and close
  background into a single object. Old flat parameters are deprecated.
- Added `NotificationConfig`, which groups notification title, icon, and
  visibility into a single object. Old flat parameters are deprecated.
- Added `SnapConfig`, which groups snap edge, margin, and position persistence
  into a single object. Old flat parameters are deprecated.
- Added `IconSource`, a polymorphic icon source with `IconSource.asset()`,
  `IconSource.network()`, and `IconSource.bytes()` constructors for
  flexible icon loading from assets, URLs, or raw byte data.

### Simplified Examples

- Simplified all **14 overlay entry points** from verbose 6-line blocks to
  single-line `FloatyOverlayApp.run()` calls (from 84 to 14 lines total).
- Rewrote `NotificationCounterOverlay` using `FloatyOverlayBuilder<int>`;
  it is now a `StatelessWidget` with zero lifecycle code.
- Rewrote `QuickActionOverlay` using `FloatyOverlayBuilder<bool>`;
  it is now a `StatelessWidget` with tap-to-toggle expand/collapse.
- Rewrote `QuickActionExample` using `FloatyDataBuilder<List<LogEntry>>`:
  incoming actions accumulate into a log via reducer, no manual subscription.

### Tests

- Added 10 new tests for `FloatyDataBuilder` (5) and `FloatyOverlayBuilder`
  (5).

## 1.1.0

### iOS Feature Parity

- iOS now supports entrance animations, snap-to-edge, position persistence,
  badge counter, theming, expand/collapse, drag events, and VoiceOver
  accessibility.
- Removed "Android only" notes from platform interface docs.
- Bumped `floaty_chatheads_ios` dependency to `^1.1.0`.

### Shared State Channel

- Added `FloatyStateChannel<T>`, a generic, type-safe channel for
  synchronizing arbitrary state between the main app and the overlay.
- Supports partial updates via `update()` and full replacements via `set()`.
- Provides a reactive `stream` of state changes and synchronous `state`
  access.
- Works with any serializable Dart model, not limited to a specific domain.

### Bidirectional Action Routing

- Added `FloatyActionRouter`, a typed, extensible action bus for
  dispatching structured commands between app and overlay.
- Register strongly-typed handlers with `on<A>()` and send actions with
  `send()`.
- Actions implement `FloatyAction` with `type` and `toJson()` for
  automatic serialization over the platform channel.

### Overlay Proxy

- Added `FloatyProxy`, which lets the overlay call app-side services (e.g.
  APIs, databases, repositories) without direct dependencies.
- `FloatyProxyHost` registers named service handlers in the main app.
- `FloatyProxyClient` invokes them from the overlay and receives
  `Future`-based responses.
- Enables clean separation of concerns between the overlay UI and
  app-side business logic.

### Overlay Survival After App Death (Android)

- The Android `FloatyContentJobService` now owns the Flutter engine
  lifecycle. The overlay survives when the main app is killed and
  automatically restores from persisted config on service restart.
- Added `FloatyConnectionState`, an overlay-side utility that tracks
  whether the main app is connected, with a reactive stream and
  synchronous getter.
- `FloatyActionRouter` now queues dispatched actions while the main
  app is disconnected and flushes them in order on reconnection.
  Configurable `maxQueueSize` and `QueueOverflowStrategy`.
- `FloatyProxyClient` fails fast with `FloatyProxyDisconnectedException`
  when the main app is unavailable, with an optional `fallback`
  parameter to provide default values instead of throwing.
- `FloatyScopeData` exposes `isMainAppConnected` for reactive overlay
  UI updates.
- The plugin automatically reconnects to an existing overlay when the
  main app restarts (hot-restart or cold launch).

## 1.0.1

- Added Android and iOS demo GIFs to README.
- Fixed foreground notification on service reuse.
- Documentation and metadata updates.

## 1.0.0

### Initial Release: Complete Rewrite

A ground-up rewrite of the floating chathead plugin, inspired by
[flutter_overlay_window](https://pub.dev/packages/flutter_overlay_window).

#### Platform Support

- **Android**: `SYSTEM_ALERT_WINDOW` overlay with foreground service,
  Facebook Rebound spring physics, and full `FlutterEngine` content panels.
- **iOS**: `UIWindow`-based PiP overlay at `.alert + 1` window level.
  No special permissions required. Supports iOS 13+.

#### Core Features

- Floating chathead bubbles rendered as system-level overlays.
- Expand / collapse Flutter widget content panels.
- Bidirectional data messaging between the main app and overlay isolate
  via `BasicMessageChannel`.
- Drag-and-drop with spring-animated snap-to-edge.
- Close target with magnetic snap and animated reveal.
- Badge counter on chathead bubbles.
- Multi-bubble support: add / remove individual chatheads by ID.

#### Theming API

- `ChatHeadTheme` model with badge colors, bubble border, shadow color,
  close tint, and overlay color palette.
- Automatic palette delivery to overlay isolate on engine start.
- `FloatyOverlay.palette` and `onPaletteChanged` stream for overlay-side
  consumption.

#### Size Presets

- `ContentSizePreset` enum: `compact`, `card`, `halfScreen`, `fullScreen`.
- Preset dimensions resolved before passing to the native layer.

#### Debug Inspector

- `debugMode` flag on `ChatHeadConfig`.
- `DebugOverlayView` (Android) with bounds rectangles, position labels,
  spring velocity HUD, and FPS counter.
- Pigeon message log (circular buffer, 50 entries).
- `FloatyOverlay.getDebugInfo()` for Dart-side debug panels.

#### Accessibility (Android)

- Full TalkBack support with content descriptions, state announcements,
  and accessibility actions on all interactive views.
- Focus management: content panel receives focus on expand, bubble
  receives focus on collapse.
- `ACTION_CLICK` ("Expand / Collapse chat") and `ACTION_DISMISS`
  ("Close chat bubble") custom actions.
- `AccessibilityLiveRegion.POLITE` on close target for automatic
  announcements.

#### Snap & Animation

- `SnapEdge` enum: `left`, `right`, `nearest`, `none`.
- Configurable snap margin in dp.
- `persistPosition`: remembers last bubble position across sessions.
- `EntranceAnimation` enum: `none`, `slideInFromLeft`, `slideInFromRight`,
  `fadeIn`.

#### Developer Experience

- Federated plugin architecture (main package on top of platform_interface, with android / ios
  implementations).
- Pigeon-generated type-safe communication between Dart and Kotlin / Swift.
- VGV-style `{@template}` / `{@macro}` documentation across all packages.
- `FloatyPermissionGate` widget for declarative permission handling.
- 12 runnable example screens in the gallery app.

#### Architecture

- `floaty_chatheads`: app-facing API
- `floaty_chatheads_platform_interface`: abstract contract + models
- `floaty_chatheads_android`: Kotlin + Pigeon implementation
- `floaty_chatheads_ios`: Swift + Pigeon implementation
