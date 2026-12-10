/// The overlay Pigeon API shared by the floaty_chatheads packages.
///
/// This library is internal to the floaty_chatheads federation: it is
/// public only so that floaty_chatheads, floaty_chatheads_android and
/// floaty_chatheads_ios use the same generated classes. It is not part of
/// the supported API and may change in any release; apps should use
/// `FloatyOverlay` from package:floaty_chatheads instead.
///
/// The classes are generated from `pigeons/floaty_overlay_api.dart`, which
/// also generates the Kotlin and Swift sides, so every overlay channel uses
/// one codec on both ends.
library;

export 'src/generated/floaty_overlay_api.g.dart'
    show FloatyOverlayFlutterApi, FloatyOverlayHostApi, OverlayPositionMessage;
export 'src/overlay_position_message_mapper.dart';
