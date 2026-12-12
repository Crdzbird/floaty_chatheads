# floaty_chatheads_platform_interface

<p align="center"><img src="https://raw.githubusercontent.com/Crdzbird/floaty_chatheads/main/media/banner.png" alt="Floaty Chatheads: floating bubble overlays for Flutter on Android and iOS" /></p>

[![style: very good analysis][very_good_analysis_badge]][very_good_analysis_link]
[![License: MIT][license_badge]][license_link]

The platform interface for [`floaty_chatheads`][main_link], the successor to
[`floaty_chathead`](https://pub.dev/packages/floaty_chathead).

This package defines the abstract contract (`FloatyChatheadsPlatform`)
and the configuration models shared by the Android and iOS
implementations. Apps use `floaty_chatheads` and never depend on this
package directly, except in tests that install a `FakeFloatyPlatform`
from `package:floaty_chatheads/testing.dart`.

## Usage

To implement a new platform-specific implementation of `floaty_chatheads`,
extend `FloatyChatheadsPlatform` with an implementation that performs the
platform-specific behavior, and register it via
`FloatyChatheadsPlatform.instance`.

When no platform package has registered itself, for example on web or
desktop, the default instance throws on every call. There is no
method-channel fallback.

## Models

| Model | Description |
|---|---|
| `ChatHeadConfig` | Full overlay configuration sent to the platform. Apps build it through `FloatyOptions`. |
| `ChatHeadTheme` | Badge colors, bubble border, shadow, close tint, overlay palette |
| `ChatHeadSemantics` | The text TalkBack and VoiceOver read: labels, hints, action names and announcements (new in 4.1.0) |
| `ChatHeadAssets`, `IconSource` | Bubble and close target images from assets, the network or bytes |
| `NotificationConfig`, `NotificationVisibility` | Android foreground service notification |
| `SnapConfig`, `SnapEdge` | Edge snapping and position persistence |
| `ContentSizePreset` | Named sizes: `compact`, `card`, `halfScreen`, `fullScreen` |
| `PanelAnchor` | Where the panel opens: `below`, `above`, `auto` |
| `EntranceAnimation` | `none`, `pop`, `slideFromEdge`, `fade` |
| `OverlayFlag` | Window behavior: `defaultFlag`, `clickThrough`, `focusPointer` |
| `AddChatHeadConfig` | ID, icon and spoken label for adding a bubble to the group |
| `OverlayPosition` | x/y coordinates of the overlay |
| `FloatyOverlayNotReadyException` | Thrown when the overlay does not report ready in time |

See the [`floaty_chatheads` README][main_link] for how these are used.

[main_link]: https://pub.dev/packages/floaty_chatheads
[license_badge]: https://img.shields.io/badge/license-MIT-blue.svg
[license_link]: https://opensource.org/licenses/MIT
[very_good_analysis_badge]: https://img.shields.io/badge/style-very_good_analysis-B22C89.svg
[very_good_analysis_link]: https://pub.dev/packages/very_good_analysis
