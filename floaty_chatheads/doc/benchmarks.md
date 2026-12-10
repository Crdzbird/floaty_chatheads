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

- Show, new engine: `Floaty.show` until the overlay sends its first
  message, alternating two entry points so every run starts a new engine.
- Show, reused engine: the same, showing the same entry point again.
- Round trip: the main app sends a map, the overlay echoes it, the main app
  receives the echo.
- Expand and collapse: `FloatyChatheads.expand` or `collapse` until the
  overlay's `onExpanded` or `onCollapsed` callback reports back.
- Icon frames: frames an animated `iconBuilder` sends to native per
  second, and how many it still sends after the overlay closed itself.

Emulator and simulator numbers vary by about 2x between runs, so treat
small differences as noise. The icon column is exact.

## Android, API 24 emulator, profile mode

| Metric | 3.0.0 median | 3.0.0 p95 | 3.0.1 median | 3.0.1 p95 |
|---|---|---|---|---|
| Show, new engine (ms) | 85.0 | 103.2 | 41.8 | 70.6 |
| Show, reused engine (ms) | 71.8 | 101.3 | 46.2 | 63.5 |
| Round trip, 1 KB (ms) | 0.3 | 1.3 | 0.3 | 1.2 |
| Round trip, 100 KB (ms) | 12.1 | 19.4 | 9.9 | 13.6 |
| Expand (ms) | 232.4 | 234.3 | 233.8 | 249.5 |
| Collapse (ms) | 47.3 | 50.8 | 50.4 | 68.3 |
| First show of the session (ms) | 425.9 | | 92.0 | |
| Animated icon frames per second | 24.0 | | 24.3 | |
| Icon frames sent in the 2 s after the overlay closed | 49 | | 0 | |

The 3.0.0 row of the last metric is the battery bug fixed in 3.0.1: an
animated icon kept rendering after the overlay closed itself.

## iOS, iPhone 18 Pro simulator, debug mode

| Metric | 3.0.0 median | 3.0.0 p95 | 3.0.1 median | 3.0.1 p95 |
|---|---|---|---|---|
| Show, new engine (ms) | 370.5 | 419.6 | 331.2 | 366.4 |
| Show, reused engine (ms) | 326.8 | 359.8 | 357.0 | 391.0 |
| Round trip, 1 KB (ms) | 0.3 | 3.5 | 0.4 | 4.6 |
| Round trip, 100 KB (ms) | 3.7 | 5.3 | 4.1 | 6.6 |
| Expand (ms) | 330.7 | 332.1 | 330.5 | 333.0 |
| Collapse (ms) | 330.5 | 331.6 | 330.4 | 331.4 |
| First show of the session (ms) | 417.5 | | 459.1 | |
| Animated icon frames per second | 0.0 | | 0.0 | |
| Icon frames sent in the 2 s after the overlay closed | 0 | | 0 | |

iOS draws the bubble with a Flutter widget, so the animated icon sends no
frames to native. Debug mode makes iOS shows slower than they are in a
release build.
