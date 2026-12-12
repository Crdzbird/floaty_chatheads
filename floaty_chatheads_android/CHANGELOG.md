# Changelog

## 4.1.0

- `ChatHeadConfig.stayReadyInForeground`: with auto-launch, the service
  keeps running without a window while the app is in the foreground, so
  swiping the app away from Recents no longer ends the process before
  the chathead shows. A show made in the foreground waits for the
  background.
- Auto-launch counts an activity that was already started when the show
  was made, so the chathead does not appear while another activity of
  the app is still on screen.
- Uses `ChatHeadConfig.semantics` for the bubble label, hint, badge
  text, action names, close target and panel labels, and the five
  announcements. Unset fields keep the built-in English text.
- Uses `AddChatHeadConfig.label` as the label of an added bubble,
  falling back to the configured label and then "Chat bubble" plus its
  ID.
- Saves the text with the configuration, so auto-launch and restore keep
  it. Configurations saved by earlier versions load with the built-in
  text.
- TalkBack now finds the collapsed bubble. The labeled bubble views sit
  in the full-screen overlay window, which Android hides from
  accessibility services while it ignores touches, so TalkBack found
  nothing while collapsed. The small bubble window now carries the top
  bubble's label, hint and actions; in the open row each bubble is read
  with its own label.
- The bubble's expand, collapse and close actions now work from
  TalkBack's actions menu. Before, they were listed but did nothing.
- TalkBack speaks the close target's label when a dragged bubble snaps
  onto it. The target itself can't take TalkBack focus during a drag.
- Depends on `floaty_chatheads_platform_interface` ^4.1.0.

## 4.0.0

- Version aligned with `floaty_chatheads` 4.0.0 and depends on
  `floaty_chatheads_platform_interface` ^4.0.0. No native or Dart
  changes.

## 3.3.0

Internal restructure; behaviour is unchanged.

- The overlay runs through a process-wide `OverlaySession` that holds
  immutable `OverlaySettings` in place of the old mutable statics. The
  service only runs the notification and the foreground lifecycle and is
  renamed `FloatyOverlayService`; the plugin's manifest declares it, so
  apps need no change.
- `ChatHeads`, the plugin and the service are split into small parts,
  and the pure logic (layout, fling, start mode, settings) has JVM unit
  tests.
- Settings are saved as one value. Settings saved by 3.2.0 are still
  read.
- After a rotation the hidden close target moves to its spot for the new
  size. It could stay on screen at the right edge before.
- The overlay Pigeon API is generated from the shared schema in
  `floaty_chatheads_platform_interface`.
- Dead code is removed.

## 3.2.0

- After a rotation, a foldable or multi-window resize, a collapsed bubble
  goes back to its edge inside the new screen, and an expanded row and
  panel are laid out again. A panel larger than the screen is shrunk so
  it never covers the bubble row.
- The screen size comes from the current window metrics on API 30 and
  later, without navigation bars and display cutouts.
- Back while expanded asks the overlay's navigator to pop a route and
  collapses the panel when there is nothing to pop. On API 33 and later
  this uses `OnBackInvokedCallback`, so it works with predictive back.
- The main app's role goes to an engine attached to an Activity: a
  headless engine (a push or background isolate) that attaches first no
  longer keeps it once the UI engine attaches.
- `resizeContent` supports the half-screen height (-2), as `showChatHead`
  already did.
- Replaced the unmaintained Facebook Rebound library with a small built-in
  spring solver that uses the same Origami tension, friction, bounciness
  and speed tuning, so drags, flings, snaps, the close target and the
  panel scale move as before. The `com.facebook.rebound` dependency and
  its consumer keep rule are gone; springs still advance once per frame
  from one Choreographer callback that runs only while a spring moves.

## 3.1.0

- The message relay forwards raw bytes between engines, and native
  messages use `StandardMessageCodec`. Every message is still answered
  exactly once.
- One `FlutterEngineGroup` per process. `showChatHead` starts the engine
  first, in parallel with icon loading, and the notification icon loads
  in parallel with the others.
- A new overlay engine relays its messages to the main app from the
  moment it starts, so its ready announcement arrives while the service
  is still starting. A show returns in about 28 ms instead of 42 to 46
  ms. When a show adopts a prewarmed or kept-warm engine whose overlay
  already listens, the plugin announces it at once (about 11 ms).
- New `prewarmEngine` and `keepEngineWarmMs` support. An engine that runs
  without a visible overlay answers overlay host calls with no-ops
  instead of channel errors.
- Expanding no longer waits a fixed 200 ms; a fresh engine is shown on its
  first frame.
- While collapsed and idle, the full-screen root view is removed from
  layout and the overlay engine is paused.
- Bubble window updates are coalesced to one per frame, the position is
  saved when the spring rests, all springs share one `SpringSystem` and
  are destroyed on removal.
- `updateChatHeadIcon` runs on a background task queue. Icons are
  downsampled to the bubble size, the frame renderer never overwrites a
  frame on screen, and bitmaps are released on close.
- New `setChatHeadIconLoop` repeats pre-rendered frames natively.
- Debug log strings are only built when debug mode is on.

## 3.0.1

Bug-fix release. No public API changes.

- `showChatHead` checks the overlay permission first and fails with a
  `permission_denied` error instead of crashing the app, and any failure
  while showing now returns `show_failed` instead of leaving the Dart call
  waiting forever.
- A service restarted by the system after the overlay permission was
  revoked, or without a saved entry point, stops itself instead of
  crash-looping or showing an empty bubble.
- `autoLaunchOnBackground` keeps working after any number of foreground
  and background cycles. A background start refused by Android 12+ is
  logged instead of crashing.
- The overlay receives `onClosed` before its engine is destroyed (the
  engine goes after the overlay answers, or after 500 ms). Re-showing no
  longer reports a false close to the main app.
- The message relay answers every message exactly once in both
  directions, so `Floaty.send` completes even when the overlay closes
  mid-message.
- The overlay palette is sent again on the overlay's first answer, so a
  slow overlay start no longer loses its colors.
- The close target appears only once a drag passes the touch slop, not on
  every tap. A cancelled drag (for example the notification shade pulled
  down) snaps the bubble back instead of leaving it scaled down.
- Fling velocity includes the final touch event, and close-target capture
  and vertical clamping use the same coordinates as the bubble.
- `com.google.android.material` is no longer a dependency, so apps stop
  shipping its resources. AGP 9.5.3, Kotlin Gradle Plugin 2.5.0,
  mockito 5.25.0, Pigeon 30.0.4.
- New JVM unit tests (JUnit 6).

## 3.0.0

> **Breaking release.** Minimum Flutter 3.44 / Dart 3.12, iOS 15, Android
> API 24. Built-in Kotlin end to end. See the migration notes at the end.

- `entryPointLibrary` support (three-argument `DartEntrypoint`), persisted
  with the rest of the config.
- `showChatHead` completes once the overlay isolate is listening and
  throws `FloatyOverlayNotReadyException` (after closing the overlay) when
  it never starts.
- The overlay engine is reused when the chathead is shown again with the
  same entry point, and replaced when the entry point changes.
- Animated icon frames render into reused, triple-buffered bitmaps with a
  precomputed shadow; frames that arrive during a render are coalesced
  per bubble. Replaces `OverlayBitmapPool`.
- Default bubble and close-target icons decode once at native size; the
  touch tracker skips no-op WindowManager updates; debug mode stops its
  frame callback on close.
- `POST_NOTIFICATIONS` declared and requested on Android 13+.
- The collapsed bubble stack is drawn in its own small touchable window
  (`BubbleWindow`) that follows the top bubble, instead of in the
  full-screen window that Android 12+ caps at 80 percent opacity. The
  bubble is now fully opaque, and fling velocity is measured in screen
  coordinates.
- The bubble window excludes its bounds from system gestures, so dragging
  an edge-snapped bubble no longer triggers Back.
- `NotificationConfig.visibility` honored; channel name and running text
  moved to overridable string resources; explicit `specialUse` foreground
  service type on Android 14+.
- `showChatHead` fails with `not_attached` instead of silently succeeding
  without an engine; the Activity is no longer required to show.
- Restore-after-death: the auto-registered overlay-engine plugin instance
  no longer claims the main-app slot.
- Removed unused `WAKE_LOCK` permission, unused `colors.xml`, and the
  deprecated `package` attribute from the manifest; added
  `consumer-rules.pro`.
- Built-in Kotlin: no Kotlin Gradle Plugin is applied; `kotlin {}`
  compiler options, Java 17. AGP 9.5, compileSdk 36, androidx.core 1.18,
  Material 1.14. Pigeon 29.0.11 with callback-style native signatures.
- `FloatyChatheadsAndroid` is now `final`.
- Minimum Flutter 3.44 / Dart 3.12.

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
- On Android, `above` snaps the expanded bubble row to the bottom of the
  screen so the panel has room above it. The anchor is resolved once per
  expand (no mid-animation flips) and survives `persistOnAppClose`
  restarts.

- **fix**: calling `FloatyOverlay.getOverlayPosition()` from the overlay
  isolate crashed with a decode error because the overlay isolate's Pigeon codec
  assigns different type tags than the platform contract serving the same
  channels. Shared overlay channels now use only standard-codec payloads
  (`getOverlayPosition` returns a map, `updateFlag` takes the enum index).

- **fix**: the expanded panel was hard-coded to x=0 (assumed a
  full-width panel), so card-sized panels on wide/tablet screens rendered at
  the left edge while the bubble sat on the right. The panel now follows
  the active bubble's edge and is clamped on-screen; the scale-animation
  pivot tracks the bubble.

### Chores

- `compileSdk` 35 to 36; standalone build AGP 8.12 to 9.2. The
  dual-compat conditional KGP pattern is retained: it keeps Flutter
  3.27 to 3.43 consumers building today and activates Built-in Kotlin
  automatically once Flutter's tooling stops applying KGP to plugins.
- Pigeon regenerated with 26.3.x.
- Internal cleanup: expand logic deduplicated (was copied in three
  places), window-flag toggling extracted into a helper, velocity
  thresholds named.

## 2.0.0

> **Released as part of the floaty_chatheads 2.0 line.** See the main
> package CHANGELOG for the full migration guide.

### Toolchain (BREAKING)

- Android `minSdk` raised to **24** (was 23).
- `compileSdk` bumped to 35 (Android 15).
- Plugin Java/Kotlin JVM target raised to 11 (was 1.8).
- Dart SDK floor `^3.0.0`, Flutter floor `>=3.10.0`, the bare
  minimum the Dart code requires (`final class`, `sealed class`,
  records, pattern matching). The Kotlin Gradle setup stays on the
  legacy `apply plugin: 'kotlin-android'` + `kotlinOptions { ... }`
  pattern so it works on every Flutter version with Kotlin support.
- Pigeon constraint normalized to `^26.3.3`.
- Depends on `floaty_chatheads_platform_interface: ^2.0.0`.

### Built-in Kotlin migration deferred

`android/build.gradle` keeps the legacy pattern:

```groovy
plugins {
    id "com.android.library"
    id "kotlin-android"
}

android {
    // ...
    kotlinOptions {
        jvmTarget = '11'
    }
}
```

Switching to Flutter's Built-in Kotlin pattern (top-level
`kotlin { compilerOptions { ... } }` and conditional KGP application)
would require Kotlin Gradle Plugin 2.0+, which Flutter only ships
starting at 3.27. Adopting it would lock out every consumer on
Flutter 3.10 to 3.26 just to silence one warning.

On Flutter 3.44+ you will see:

> WARNING: Your app uses the following plugins that apply Kotlin
> Gradle Plugin (KGP): floaty_chatheads_android, ...

That's intentional. When Flutter promotes the warning to a hard
error, this plugin will migrate to Built-in Kotlin in a major
release; until then, compatibility with the 3.10 to 3.43 install base
is the priority. See
<https://docs.flutter.dev/release/breaking-changes/migrate-to-built-in-kotlin/for-plugin-authors>
for the migration path.

### Internals

- `showChatHead` now delegates default-value resolution to
  `ChatHeadConfigResolver` in `floaty_chatheads_platform_interface`,
  eliminating duplication with the iOS Dart shim. Pigeon
  enum/message construction stays in this package.

## 1.1.0

### Enhancements

- **Widget-based chathead icons.** The chathead bubble icon can now be
  any Flutter widget (rendered to an image via the Dart offscreen
  pipeline). Supports static widgets and animated widgets with
  per-frame RGBA updates through the new `updateChatHeadIcon` Pigeon
  method. Bitmap creation from RGBA bytes runs on `Dispatchers.Default`
  to keep the main thread free.
- **Widget-based close icons.** The close target icon and background
  can also be Flutter widgets. Widget-rendered close icons are scaled
  to the full close-target size (64 dp) instead of the 28 dp default,
  so the widget design controls the visual appearance.
- Added `closeIconIsWidget` / `closeBackgroundIsWidget` flags to
  `OverlayConfig` for size-aware scaling in `Close.kt`.

### Dependencies

- Bumped `floaty_chatheads_platform_interface` to `^1.0.5`.

## 1.0.7

### Enhancements

- **Added `autoLaunchOnBackground` support.** The plugin registers
  `Application.ActivityLifecycleCallbacks` to detect when all
  activities leave the foreground. When enabled, the chathead is
  shown automatically on background and dismissed on foreground.
- **Added `persistOnAppClose` support.** Controls whether the
  foreground service returns `START_STICKY` (survives app death)
  or `START_NOT_STICKY` (stops on main app disconnect). When
  disabled, the service calls `closeWindow(true)` as soon as the
  main app disconnects.
- Both new flags are persisted to SharedPreferences for recovery
  after a `START_STICKY` restart.

### Performance

- **Migrated from `ExecutorService` to Kotlin Coroutines.**
  All icon I/O (asset, network, byte-array decoding) now runs on
  `Dispatchers.IO` via structured `async`/`await`, replacing the
  previous `ExecutorService` + `Callable` approach. The main thread
  is never blocked: each icon load has an individual
  `withTimeoutOrNull` guard.
- **Added `CoroutineScope` lifecycle management.** A `SupervisorJob`-backed
  scope (`pluginScope`) is created in `onAttachedToEngine` and cancelled
  in `onDetachedFromEngine`, ensuring all in-flight coroutines are
  cleaned up when the plugin is detached.

### Bug Fixes

- **Fixed chathead freeze caused by async race condition.**
  `showChatHead` and `addChatHead` are now `@async` Pigeon methods.
  The Dart `Future` resolves only after the overlay window is fully
  created, preventing the half-initialized state that caused the
  overlay to appear frozen.

### Dependencies

- Added `kotlinx-coroutines-android:1.7.3`.

## 1.0.6

### Bug Fixes

- **Fixed `CompletableFuture` crash on Android 6.0 (API 23).**
  `CompletableFuture.supplyAsync` requires API 24+, but the module's
  `minSdkVersion` is 23. Replaced with `ExecutorService` +
  `Callable` (available since API 1) for parallel icon loading.
- **Fixed resource leak in `loadBitmapFromNetwork`.** `InputStream` and
  `HttpURLConnection` are now released via `use { }` and a `finally`
  block, ensuring cleanup even if `BitmapFactory.decodeStream` throws.

## 1.0.5

### Bug Fixes

- **Fixed chathead close crash when GPS streaming is active.** Removing
  the `FlutterView` from its parent during the drag-to-close gesture
  while the overlay engine was still processing GPS data caused a 300ms
  window of orphaned rendering. The redundant `content.removeAllViews()`
  call was removed, since `closeWindow(true)` already handles cleanup via
  `detachEngine()`.
- **Fixed foreground service not stopping after chathead close.** The
  `destroyEngine()` call threw an exception (self-destructing engine
  from Pigeon handler), preventing `stopSelf()` from being reached.
  Reordered service teardown so `stopForeground()` and `stopSelf()`
  execute before `destroyEngine()`, with the latter wrapped in a
  try/catch.
- **Fixed NPE in `hideChatHeads` delayed callback.** Replaced
  `FloatyContentJobService.instance!!` force-unwrap with safe call `?.`
  to handle cases where the service is already destroyed.

### Enhancements

- **Deferred connection signal on app restart.** `onAttachedToEngine`
  no longer sends `connected:true` to the overlay immediately when an
  existing service is detected. Instead it sets up the message relay
  via `onMainAppRelay()` and defers the connection signal until
  `isChatHeadActive()` is called from the Dart side, which acts as an
  implicit "ready" signal that guarantees channel handlers are
  registered before the overlay flushes its action queue.
- **Native close notification to main app.** When the chathead is
  closed via drag-to-close or the overlay's close button, the native
  layer now sends a system envelope message to the main Dart isolate
  so `FloatyChatheads.onClosed` fires reliably.
- **Extracted magic delay constants.** Replaced inline delay numbers
  with named companion-object constants (`CLOSE_DELAY_MS`,
  `HIDE_DELAY_MS`, `EXPAND_CONTENT_DELAY_MS`).
- **Improved null safety in `onSpringUpdate`.** Replaced ~10
  `topChatHead!!` force-unwraps with a safe local binding.
- **DRY: consolidated `hideChatHeads()`.** Merged two near-identical
  branches into a single method with an `isClosed` parameter.
- **DRY: extracted `notifyOverlay()` helper.** Consolidated 5
  repeated Pigeon notification methods into a single inline function.
- **Added `NotificationConfig.description` support.** The foreground
  notification now shows a custom title and body text when
  `description` is provided.

## 1.0.4

### Bug Fixes

- **Fixed overlay and main app communication completely broken.** When
  `FlutterEngineGroup.createAndRunEngine()` creates the overlay engine,
  it auto-registers all plugins, including `FloatyChatheadsPlugin`.
  This second `onAttachedToEngine` call overwrote the companion-object
  `activeInstance` and `mainMessenger` with the overlay engine's
  instances, causing all messages from the overlay to loop back to the
  overlay instead of reaching the main Dart isolate. Added an
  `activeInstance != null` guard in `onAttachedToEngine` to skip setup
  on the overlay engine, and a matching `isMainEnginePlugin` guard in
  `onDetachedFromEngine` to prevent the overlay engine from tearing
  down the main engine's state.

### Metadata

- Shortened pubspec description to meet pub.dev 60 to 180 character guideline.
- Added `example/example.md` for the pub.dev example tab.

## 1.0.3

### Enhancements

- **Upgraded Pigeon to 26.2.3.** Regenerated all Dart and Kotlin Pigeon
  bindings. No API surface changes; the upgrade picks up codec and
  code-generation improvements from the latest Pigeon release.

## 1.0.2

### Enhancements

- **Debug logs are now optional and silent by default.** All native
  `Log.d/w/e` output is gated behind `Managment.debugMode`. Developers
  enable verbose logging by setting `debugMode: true` in `ChatHeadConfig`;
  production builds produce zero log noise. Three convenience helpers
  (`Managment.logD`, `logW`, `logE`) replace every raw `Log.*` call
  across `FloatyContentJobService`, `FlutterContentPanel`, and `ChatHeads`.

### Bug Fixes

- **Fixed content panel rendering fullscreen on subsequent launches.**
  The root cause was a two-stage data loss: when the service had not
  started yet, `showChatHead()` only persisted the entry point to
  `SharedPreferences`, omitting content dimensions and all other config.
  When the service's `onCreate()` later called `restoreConfig()`, it
  overwrote the in-memory `Managment` values with `null`, causing
  `createWindow()` to skip `setContentSize()` and fall back to
  `MATCH_PARENT`. The fix saves the **full config** to SharedPreferences
  in the plugin's else branch and adds a defensive guard in `onCreate()`
  to skip `restoreConfig()` when `Managment` is already populated.
- Fixed content panel dimensions and touch interaction leaking between
  chathead sessions. The plugin now explicitly tears down stale windows
  and calls `createWindow()` directly with fresh `Managment` values
  instead of deferring to `onStartCommand()`.

## 1.0.1

- Documentation and metadata updates.


## 1.0.0

### Initial Release

- Android implementation of `floaty_chatheads` using `SYSTEM_ALERT_WINDOW`.
- Pigeon-generated type-safe communication between Dart and Kotlin.
- Facebook Rebound spring physics for bubble drag and snap animations.
- Foreground service with configurable notification.
- Separate `FlutterEngine` for overlay content panels.
- Theming support: badge colors, bubble border, shadow, close tint.
- Overlay palette delivery to Flutter overlay isolate.
- Size preset resolution with half-screen and full-screen sentinels.
- Debug overlay view with bounds, spring HUD, FPS counter, and
  Pigeon message log.
- Full TalkBack accessibility: content descriptions, state announcements,
  focus management, and custom accessibility actions.
- Snap-to-edge with configurable margin and position persistence.
- Entrance animations: slide-in and fade-in variants.
- Badge counter updates from both main app and overlay.
- Programmatic expand / collapse.
