# Floaty Chatheads Widgets

<p align="center"><img src="https://raw.githubusercontent.com/Crdzbird/floaty_chatheads/main/media/banner.png" alt="Floaty Chatheads: floating bubble overlays for Flutter on Android and iOS" /></p>

[![style: very good analysis][very_good_analysis_badge]][very_good_analysis_link]
[![License: MIT][license_badge]][license_link]

Ready-made overlay widgets for
[`floaty_chatheads`](https://pub.dev/packages/floaty_chatheads). Run one
as the overlay of a chathead, or use it inside your own panel.

| Widget | What it shows |
|---|---|
| `FloatyMiniPlayer` | Album art, title, subtitle, a progress bar, previous, play or pause, next and close buttons. |
| `FloatyNotificationCard` | A toast-style card with a leading icon, title, body, a dismiss button and `FloatyNotificationAction` buttons. |

Both widgets were part of `floaty_chatheads` until 3.3.0 and moved here
in 4.0.0 without API changes. Version 4.0.0 works with every
`floaty_chatheads` 4.x release, 4.1.0 included.

<img src="https://raw.githubusercontent.com/Crdzbird/floaty_chatheads/main/media/demo_player.gif" width="220" alt="A mini player overlay that stays in sync with the app" />

## Install

```yaml
dependencies:
  floaty_chatheads: ^4.0.0
  floaty_chatheads_widgets: ^4.0.0
  material_ui: ^1.13.0
```

Requires Flutter 3.47 or later and Dart 3.13.

## Mini player

The overlay renders the player and sends button taps to the app; the
app sends the track state back with `Floaty.send`.

```dart
import 'dart:async';

import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:floaty_chatheads_widgets/floaty_chatheads_widgets.dart';
import 'package:material_ui/material_ui.dart';

@pragma('vm:entry-point')
void overlayMain() => FloatyOverlayApp.run(
  FloatyMiniPlayer(
    title: 'Now playing',
    subtitle: 'Artist',
    isPlaying: true,
    progress: 0.4,
    onPlayPause: () => unawaited(FloatyOverlay.shareData({'action': 'toggle'})),
    onNext: () => unawaited(FloatyOverlay.shareData({'action': 'next'})),
    onClose: () => unawaited(FloatyOverlay.closeOverlay()),
  ),
);
```

`FloatyMiniPlayer` is a plain `StatelessWidget`. To follow live data,
build it inside a `StatefulWidget` that listens to `FloatyOverlay.onData`,
as the [example app](https://github.com/crdzbird/floaty_chatheads/tree/main/floaty_chatheads/example)
does.

## Notification card

```dart
import 'dart:async';

import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:floaty_chatheads_widgets/floaty_chatheads_widgets.dart';
import 'package:material_ui/material_ui.dart';

@pragma('vm:entry-point')
void notificationMain() => FloatyOverlayApp.run(
  FloatyNotificationCard(
    title: 'New message',
    body: 'Alice: are we still on for lunch?',
    icon: Icons.message,
    onDismiss: () => unawaited(FloatyOverlay.closeOverlay()),
    actions: [
      FloatyNotificationAction(
        label: 'Reply',
        onPressed: () => unawaited(FloatyOverlay.shareData({'reply': true})),
      ),
    ],
  ),
);
```

Show it from the app with
`Floaty.showWith(const FloatyOptions(entryPoint: 'notificationMain'))`.

## Styling

Both widgets take `backgroundColor`, `foregroundColor` and
`accentColor`. `FloatyNotificationCard` also takes `elevation` and an
`iconWidget` that replaces `icon`, and `FloatyMiniPlayer` takes an
`albumArt` widget.

## License

MIT. See [LICENSE](LICENSE).

[license_badge]: https://img.shields.io/badge/license-MIT-blue.svg
[license_link]: https://opensource.org/licenses/MIT
[very_good_analysis_badge]: https://img.shields.io/badge/style-very_good_analysis-B22C89.svg
[very_good_analysis_link]: https://pub.dev/packages/very_good_analysis
