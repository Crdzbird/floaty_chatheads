# Benchmarks

Numbers come from `example/integration_test/perf_test.dart`. Each latency
is the median and 95th percentile of 20 runs (10 for expand and collapse),
measured from the Dart call in the main app until the overlay reports back
over the message channel. Lower is better.

## How to run

Android, profile mode (the overlay permission must be granted):

```bash
cd floaty_chatheads/example
flutter build apk --profile -t integration_test/perf_test.dart
adb install -r build/app/outputs/flutter-apk/app-profile.apk
adb shell appops set com.example.verygoodcore.example SYSTEM_ALERT_WINDOW allow
flutter drive --profile --no-build \
  --use-application-binary build/app/outputs/flutter-apk/app-profile.apk \
  --driver=test_driver/integration_test.dart \
  --target=integration_test/perf_test.dart
```

iOS simulator, debug mode (profile mode needs a device):

```bash
cd floaty_chatheads/example
flutter drive -d <simulator id> \
  --driver=test_driver/integration_test.dart \
  --target=integration_test/perf_test.dart
```

Results are written to `build/integration_response_data.json`.

## What each metric means

- Show, new engine: `Floaty.showWith` until the overlay sends its first
  message, alternating two entry points so every run starts a new engine.
- Show, same entry point: the same, showing the same entry point again
  after a close.
- Show, prewarmed: `Floaty.prewarm` first, then `Floaty.showWith` for that
  entry point (new in 3.1.0).
- Round trip: the main app sends a map, the overlay echoes it, the main app
  receives the echo.
- Expand and collapse: `Floaty.expand` or `Floaty.collapse` until the
  overlay's `onExpanded` or `onCollapsed` callback reports back.
- Icon frames: frames an animated `iconBuilder` sends to native per
  second, and how many it still sends after the overlay closed itself.
  The looped row uses `iconAnimationLoop` (new in 3.1.0), which renders
  one cycle once and lets native code repeat it.

Emulator and simulator numbers vary by about 2x between runs, so treat
small differences as noise. The icon column is exact.

## Android, API 24 emulator, profile mode

Medians in ms unless noted. The last column is the 3.1.0 p95.

| Metric | 3.0.0 | 3.0.1 | 3.1.0 | 3.1.0 p95 |
|---|---|---|---|---|
| Show, new engine | 85.0 | 41.8 | 28.3 | 35.6 |
| Show, same entry point | 71.8 | 46.2 | 29.4 | 53.5 |
| Show, prewarmed | | | 11.4 | 15.0 |
| Round trip, 1 KB | 0.3 | 0.3 | 0.2 | 4.0 |
| Round trip, 100 KB | 12.1 | 9.9 | 1.8 | 6.5 |
| Expand | 232.4 | 233.8 | 24.3 | 41.7 |
| Collapse | 47.3 | 50.4 | 43.6 | 68.4 |
| First show of the session | 425.9 | 92.0 | 76.4 | |
| Animated icon frames per second | 24.0 | 24.3 | 24.3 | |
| Looped icon frames per second | | | 0 | |
| Icon frames sent in the 2 s after the overlay closed | 49 | 0 | 0 | |

The 3.0.0 row of the last metric is the battery bug fixed in 3.0.1: an
animated icon kept rendering after the overlay closed itself.

## iOS, iPhone 18 Pro simulator, debug mode

Medians in ms unless noted. The last column is the 3.1.0 p95.

| Metric | 3.0.0 | 3.0.1 | 3.1.0 | 3.1.0 p95 |
|---|---|---|---|---|
| Show, new engine | 370.5 | 331.2 | 361.1 | 590.3 |
| Show, same entry point | 326.8 | 357.0 | 325.9 | 342.7 |
| Show, prewarmed | | | 19.1 | 26.8 |
| Round trip, 1 KB | 0.3 | 0.4 | 0.3 | 1.8 |
| Round trip, 100 KB | 3.7 | 4.1 | 0.9 | 3.0 |
| Expand | 330.7 | 330.5 | 13.4 | 30.6 |
| Collapse | 330.5 | 330.4 | 13.2 | 14.7 |
| First show of the session | 417.5 | 459.1 | 396.8 | |
| Animated icon frames per second | 0.0 | 0.0 | 0.0 | |
| Icon frames sent in the 2 s after the overlay closed | 0 | 0 | 0 | |

iOS draws the bubble with a Flutter widget, so the animated icon sends no
frames to native. Debug mode makes iOS shows slower than they are in a
release build, and most of a new-engine show on iOS is the engine start
itself, which `Floaty.prewarm` and `keepEngineWarm` take off the show.

## 3.2.0 and 3.3.0

These releases change no hot path on purpose: 3.2.0 replaced Rebound
with the built-in springs and 3.3.0 restructured the native code. The
3.2.0 springs gave expand 22.4, collapse 45.8, show 30.4 and prewarmed
show 12.2 on Android, in line with 3.1.0. The 3.3.0 restructure was
measured against 3.2.0 built from the same tree, run back to back on the
same machine. Medians in ms:

| Metric | Android 3.2.0 | Android 3.3.0 | iOS 3.2.0 | iOS 3.3.0 |
|---|---|---|---|---|
| Show, new engine | 31.4 | 34.3 | 392 | 362 |
| Show, prewarmed | 13.4 | 15.9 | 19.3 | 19.0 |
| Expand | 23.7 | 21.8 | 16.8 | 16.4 |
| Collapse | 43.6 | 45.3 | 12.3 | 14.3 |

The machine was busy during these runs, so absolute numbers sit a little
above the tables above. Repeated 3.3.0 runs spread over these values in
both directions (Android show 30.5 to 34.3, prewarmed show 11.5 to
17.8), so each pair is within run to run noise.
