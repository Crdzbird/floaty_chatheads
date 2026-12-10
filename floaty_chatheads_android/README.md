# floaty_chatheads_android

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
- Built-in spring physics with the Origami tuning of Facebook Rebound
  for drag, fling and snap animations
- Pigeon-generated type-safe communication between Dart and Kotlin
- Theming: badge colors, bubble border, shadow, close tint, overlay palette
- Size presets: `compact`, `card`, `halfScreen`, `fullScreen`
- Widget and animated bubble icons rendered from Dart
- Rotation, foldable and multi-window resizes, and Back while expanded
  (with predictive back on API 33 and later)
- Debug inspector: FPS counter, spring HUD, bounds rectangles, Pigeon log
- Full TalkBack accessibility: content descriptions, state announcements,
  custom actions (expand/collapse, dismiss), and focus management
- Entrance animations, badge counter, programmatic expand and collapse,
  position persistence and a Messenger-style row of several bubbles

Requires Android 7.0 (API 24) and Flutter's built-in Kotlin (AGP 9 or
later).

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
