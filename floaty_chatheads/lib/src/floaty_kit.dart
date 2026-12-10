/// One-object communication bundles: `FloatyHostKit` for the main app and
/// `FloatyOverlayKit` for the overlay.
///
/// Messaging has one path. `Floaty.send` and `Floaty.onData` (with
/// `FloatyOverlay.shareData` and `FloatyOverlay.onData` on the overlay
/// side) carry raw data; the Kits add typed actions, state sync and RPC
/// on top; `FloatyProxyStream` carries high-frequency one-way data.
library;

export 'package:floaty_chatheads/src/kit/floaty_host_kit.dart';
export 'package:floaty_chatheads/src/kit/floaty_overlay_kit.dart';
