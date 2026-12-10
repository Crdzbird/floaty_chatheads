# floaty_chatheads_ios

[![style: very good analysis][very_good_analysis_badge]][very_good_analysis_link]
[![License: MIT][license_badge]][license_link]

The iOS implementation of [`floaty_chatheads`][main_link], the successor to
[`floaty_chathead`](https://pub.dev/packages/floaty_chathead).

## Usage

This package is [endorsed][endorsed_link], which means you can simply use
`floaty_chatheads` normally. This package will be automatically included
in your app when you do. No permissions, `Info.plist` keys or Podfile
edits are needed.

## Features

- In-app overlay `UIWindow` at `windowLevel = .alert + 1`, attached to
  the host app's scene and kept inside its safe area
- Separate `FlutterEngine` for the overlay; the collapsed bubble is the
  overlay's own Flutter view (see `FloatyBubble` and the `bubble:`
  parameter of `FloatyOverlayApp.run`)
- Pigeon-generated type-safe communication between Dart and Swift
- Drag with an interruptible spring snap, Reduce Motion support and
  position persistence in `UserDefaults`
- Rotation and Split View or Stage Manager resizes on iOS 16 and later
- Badge counter, theming, entrance animations, programmatic expand and
  collapse, content resize, overlay flags and position queries
- VoiceOver labels for the bubble, the badge and the panel contents
- iOS 15.0 or later; Swift Package Manager and CocoaPods

## Documentation

See the [`floaty_chatheads` README][main_link] and its
[iOS guide][ios_guide_link], which lists what an in-app overlay cannot do.

[main_link]: https://pub.dev/packages/floaty_chatheads
[ios_guide_link]: https://github.com/crdzbird/floaty_chatheads/blob/main/floaty_chatheads/doc/ios.md
[endorsed_link]: https://flutter.dev/docs/development/packages-and-plugins/developing-packages#endorsed-federated-plugin
[license_badge]: https://img.shields.io/badge/license-MIT-blue.svg
[license_link]: https://opensource.org/licenses/MIT
[very_good_analysis_badge]: https://img.shields.io/badge/style-very_good_analysis-B22C89.svg
[very_good_analysis_link]: https://pub.dev/packages/very_good_analysis
