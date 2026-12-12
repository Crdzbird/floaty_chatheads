# Floaty Chatheads

[![style: very good analysis][very_good_analysis_badge]][very_good_analysis_link]
[![License: MIT][license_badge]][license_link]

Floating chathead bubbles for Flutter on Android and iOS. A draggable
bubble snaps to the screen edges and expands into any Flutter widget,
running in its own engine and talking to your app over typed messages.
On Android the bubble floats above other apps and can outlive your app.

<img src="media/feat1_demo.gif" width="260" alt="Android demo" /> <img src="media/ios_demo.gif" width="260" alt="iOS demo" />

## Packages

This is a federated plugin. Apps depend only on `floaty_chatheads`;
Flutter adds the right platform package. `floaty_chatheads_widgets` is
an optional extra.

| Package | Description |
|---|---|
| [`floaty_chatheads`](floaty_chatheads/) | The app-facing API. This is what you depend on. |
| [`floaty_chatheads_platform_interface`](floaty_chatheads_platform_interface/) | The platform contract and shared models. |
| [`floaty_chatheads_android`](floaty_chatheads_android/) | Android implementation in Kotlin with Pigeon. |
| [`floaty_chatheads_ios`](floaty_chatheads_ios/) | iOS implementation in Swift with Pigeon. |
| [`floaty_chatheads_widgets`](floaty_chatheads_widgets/) | Optional ready-made overlays: a mini player and a notification card. |

## Quick start

Add `floaty_chatheads: ^4.1.0` and `material_ui: ^1.13.0` to your
dependencies (Flutter 3.47 or later, Dart 3.13), then:

```dart
@pragma('vm:entry-point')
void overlayMain() => FloatyOverlayApp.run(
  const FloatySimplePanel(title: 'Hello', child: Text('Hi from the overlay')),
  bubble: const FloatyBubble(label: 'Hello'),
);

Future<void> showChathead() async {
  await Floaty.showWith(const FloatyOptions(title: 'My chathead'));
}
```

No manifest or `Info.plist` changes are needed. The full walkthrough is
in the [package README](floaty_chatheads/README.md).

## Documentation

Start with the [package README](floaty_chatheads/README.md), then the
guides: [options](floaty_chatheads/doc/options.md),
[overlay](floaty_chatheads/doc/overlay.md),
[messaging](floaty_chatheads/doc/messaging.md),
[theming](floaty_chatheads/doc/theming.md),
[Android](floaty_chatheads/doc/android.md), [iOS](floaty_chatheads/doc/ios.md),
[testing](floaty_chatheads/doc/testing.md),
[migration](floaty_chatheads/doc/migration.md) and
[benchmarks](floaty_chatheads/doc/benchmarks.md). The
[example app](floaty_chatheads/example/) has 20 demos, and the
[changelog](floaty_chatheads/CHANGELOG.md) lists every release.

## License

MIT. See [LICENSE](LICENSE).

[license_badge]: https://img.shields.io/badge/license-MIT-blue.svg
[license_link]: https://opensource.org/licenses/MIT
[very_good_analysis_badge]: https://img.shields.io/badge/style-very_good_analysis-B22C89.svg
[very_good_analysis_link]: https://pub.dev/packages/very_good_analysis
