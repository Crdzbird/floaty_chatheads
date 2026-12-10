# Testing

Back to the [package README](../README.md).

## Testing your app

`package:floaty_chatheads/testing.dart` has fakes for unit and widget
tests, so code that shows chatheads or reacts to overlay events runs
without a device.

```dart
import 'package:floaty_chatheads/testing.dart';
```

`FakeFloatyPlatform` extends `FloatyChatheadsPlatform`, so your tests
also import `floaty_chatheads_platform_interface`. Add it to
`dev_dependencies` to satisfy the `depend_on_referenced_packages` lint.

### FakeFloatyPlatform

A drop-in platform implementation that records every call and lets you
choose return values:

```dart
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeFloatyPlatform fake;

  setUp(() {
    fake = FakeFloatyPlatform();
    FloatyChatheadsPlatform.instance = fake;
  });

  test('shows the chat overlay', () async {
    await Floaty.showWith(const FloatyOptions(entryPoint: 'chatOverlay'));
    expect(fake.showChatHeadCalled, isTrue);
    expect(fake.lastConfig?.entryPoint, 'chatOverlay');
  });

  test('reports a denied permission', () async {
    fake.permissionGranted = false;
    expect(await FloatyChatheads.checkPermission(), isFalse);
  });
}
```

| Member | Description |
|---|---|
| `permissionGranted` | Return value of `checkPermission`; `true` by default. |
| `active` | Return value of `isActive`. |
| `checkPermissionCalled`, `requestPermissionCalled`, `showChatHeadCalled`, `closeChatHeadCalled` | Whether each call happened. |
| `lastConfig` | The `ChatHeadConfig` built from your `FloatyOptions`. |
| `lastAddConfig`, `lastRemovedId` | Arguments of `addChatHead` and `removeChatHead`. |
| `lastBadgeCount` | Last `updateBadge` value. |
| `lastIconBytes`, `lastIconId`, `lastIconLoopFrames` | Icon frames sent to the native bubble. |
| `prewarmedEntryPoints` | Entry points passed to `prewarm`, in order. |
| `reset()` | Clears the recorded calls. |

`Floaty` calls go through Flutter's message channels, so initialize the
test binding first, as above. Subclass the fake to override single
calls, for example to make one throw.

### FakeOverlayDataSource

Broadcast streams and recorders for overlay-side logic. Pass its
streams to the code under test in place of the `FloatyOverlay` streams,
then drive events:

```dart
void main() {
  test('counts taps', () async {
    final fake = FakeOverlayDataSource();
    final taps = <String>[];
    fake.tapController.stream.listen(taps.add);

    fake
      ..emitTapped('default')
      ..emitData({'action': 'refresh'})
      ..sendData({'reply': 'ok'});
    await Future<void>.delayed(Duration.zero);

    expect(taps, ['default']);
    expect(fake.lastSentData, {'reply': 'ok'});
    await fake.dispose();
  });
}
```

It has a controller per overlay stream (`dataController`,
`tapController`, `closeController`, `expandController`,
`collapseController`, `dragStartController`, `dragEndController`),
matching `emit` methods, and `sendData` with `lastSentData` and
`sentData` to record what the overlay would send.

### Widget icons in tests

The Flutter test harness cannot read pixels from rasterised images, so
code that renders widget icons (`FloatyIconOptions`,
`widgetToIconSource`, `FloatyWidgetRenderer`) needs synthetic bytes. Set
`FloatyWidgetRenderer.testImageEncoder` in `setUp` and clear it in
`tearDown`:

```dart
void main() {
  setUp(() {
    FloatyWidgetRenderer.testImageEncoder = (image, format) async =>
        ByteData(image.width * image.height * 4);
  });

  tearDown(() => FloatyWidgetRenderer.testImageEncoder = null);
}
```

`testing.dart` exports `FloatyWidgetRenderer` for this. The top-level
`testImageEncoder` in the main barrel is deprecated.

## Testing the plugin itself

From the repository root:

```bash
cd floaty_chatheads && flutter test --coverage
cd floaty_chatheads_platform_interface && flutter test
cd floaty_chatheads_android && flutter test
cd floaty_chatheads_ios && flutter test
```

Native unit tests run through the example app:

```bash
cd floaty_chatheads/example/android
./gradlew :floaty_chatheads_android:testDebugUnitTest

cd floaty_chatheads/example/ios
xcodebuild test -workspace Runner.xcworkspace -scheme Runner \
  -destination 'platform=iOS Simulator,name=<simulator name>'
```

`example/integration_test/perf_test.dart` measures show, message round
trip, expand and collapse latency, and animated icon traffic. How to
run it and the results per release are in [benchmarks.md](benchmarks.md).
