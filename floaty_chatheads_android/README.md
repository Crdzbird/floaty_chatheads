# floaty_chatheads_android

<p align="center"><img src="https://raw.githubusercontent.com/Crdzbird/floaty_chatheads/main/media/banner.png" alt="Floaty Chatheads: floating bubble overlays for Flutter on Android and iOS" /></p>

[![style: very good analysis][very_good_analysis_badge]][very_good_analysis_link]
[![License: MIT][license_badge]][license_link]

The Android implementation of [`floaty_chatheads`][main_link], the successor to
[`floaty_chathead`](https://pub.dev/packages/floaty_chathead).

## Usage

This package is [endorsed][endorsed_link], which means you can simply use
`floaty_chatheads` normally. This package will be automatically included
in your app when you do. Its manifest declares every permission and the
`FloatyOverlayService` foreground service, so there is nothing to add.

## Features

- `SYSTEM_ALERT_WINDOW` overlay hosted by a foreground service, which can
  outlive the app process
- Built-in spring physics (the Origami tuning from Facebook Rebound,
  with no extra dependency) for drag, fling and snap animations
- Pigeon-generated type-safe communication between Dart and Kotlin
- Theming: badge colors, bubble border, shadow, close tint, overlay palette
- Size presets: `compact`, `card`, `halfScreen`, `fullScreen`
- Widget and animated bubble icons rendered from Dart
- Rotation, foldable and multi-window resizes, and Back while expanded
  (with predictive back on API 33 and later)
- Debug inspector: FPS counter, spring HUD, bounds rectangles, Pigeon log
- TalkBack: the collapsed bubble is reachable and offers expand, collapse
  and close actions, the close target is spoken when a dragged bubble
  snaps onto it, and every label, hint and announcement can be replaced
  with your own text (`FloatyOptions.semantics`, new in 4.1.0)
- Entrance animations, badge counter, programmatic expand and collapse,
  position persistence and a Messenger-style row of several bubbles,
  each with its own spoken label
- Auto-launch when the user leaves the app, optionally kept ready while
  the app is open (`stayReadyInForeground`) and restored after the app
  is closed

Requires Android 7.0 (API 24) and Flutter's built-in Kotlin (AGP 9 or
later).

<img src="https://raw.githubusercontent.com/Crdzbird/floaty_chatheads/main/media/demo_basics.gif" width="200" alt="A bubble is shown, dragged, opened and dragged onto the close target" /> <img src="https://raw.githubusercontent.com/Crdzbird/floaty_chatheads/main/media/demo_multi.gif" width="200" alt="Several bubbles expand in a row" /> <img src="https://raw.githubusercontent.com/Crdzbird/floaty_chatheads/main/media/demo_player.gif" width="200" alt="A mini player panel in sync with the app" />

## Documentation

See the [`floaty_chatheads` README][main_link] and its
[Android guide][android_guide_link].

[main_link]: https://pub.dev/packages/floaty_chatheads
[android_guide_link]: https://github.com/crdzbird/floaty_chatheads/blob/main/floaty_chatheads/doc/android.md
[endorsed_link]: https://flutter.dev/docs/development/packages-and-plugins/developing-packages#endorsed-federated-plugin
[license_badge]: https://img.shields.io/badge/license-MIT-blue.svg
[license_link]: https://opensource.org/licenses/MIT
[very_good_analysis_badge]: https://img.shields.io/badge/style-very_good_analysis-B22C89.svg
[very_good_analysis_link]: https://pub.dev/packages/very_good_analysis
