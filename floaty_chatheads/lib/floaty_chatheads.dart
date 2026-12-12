/// Floaty Chatheads, a Flutter federated plugin for floating chathead
/// bubbles on Android and iOS.
///
/// {@macro floaty}
///
/// ## Where to start
///
/// Most apps need only this barrel. Pick the right entry point for your
/// situation:
///
/// - **Show a chathead from your app:** [Floaty.showWith] with a
///   [FloatyOptions], one call that handles the overlay permission. Use
///   [FloatyController] for a `ChangeNotifier`-driven setup.
/// - **Build the overlay UI:** wrap your overlay in [FloatyOverlayApp] or
///   [FloatyOverlayScope]; [FloatyOverlayApp.runScoped] adds a
///   [FloatyScope] for reactive access to overlay events.
/// - **Messaging:** one path. [Floaty.send] and [Floaty.onData] carry raw
///   data; [FloatyHostKit] (main app side) and [FloatyOverlayKit]
///   (overlay side) add action routing, state sync and RPC in a single
///   disposable.
/// - **High-frequency one-way data:** [FloatyProxyStream] with
///   [StreamKey].
/// - **Permission, extra bubbles and icons:** [Floaty.checkPermission],
///   [Floaty.addChatHead], [Floaty.updateIcon] and the icon animation
///   calls, all on [Floaty].
///
/// Ready-made overlays such as a mini player and a notification card
/// live in the separate `floaty_chatheads_widgets` package.
///
/// ## Advanced usage
///
/// For the messaging primitives behind the Kits (`FloatyActionRouter`,
/// `FloatyStateChannel`, `FloatyProxyHost`, `FloatyProxyClient`) and the
/// offscreen widget renderer (`FloatyWidgetRenderer`), import:
///
/// ```dart
/// import 'package:floaty_chatheads/advanced.dart';
/// ```
///
/// ## Testing
///
/// `import 'package:floaty_chatheads/testing.dart';` for a
/// `FakeFloatyPlatform` and other test utilities.
library;

import 'package:floaty_chatheads/floaty_chatheads.dart';

export 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart'
    show
        AddChatHeadConfig,
        AssetIconSource,
        BytesIconSource,
        ChatHeadAssets,
        ChatHeadConfig,
        ChatHeadSemantics,
        ChatHeadTheme,
        ContentSizePreset,
        EntranceAnimation,
        FloatyOverlayNotReadyException,
        IconSource,
        NetworkIconSource,
        NotificationConfig,
        NotificationVisibility,
        OverlayFlag,
        OverlayPosition,
        PanelAnchor,
        SnapConfig,
        SnapEdge;

export 'src/animated_widget_icon.dart';
export 'src/floaty.dart';
export 'src/floaty_action_router.dart'
    show ActionKey, FloatyAction, QueueOverflowStrategy;
export 'src/floaty_connection_state.dart';
export 'src/floaty_controller.dart';
export 'src/floaty_icon_options.dart';
export 'src/floaty_kit.dart';
export 'src/floaty_options.dart';
export 'src/floaty_overlay.dart';
export 'src/floaty_overlay_app.dart';
export 'src/floaty_overlay_scope.dart';
export 'src/floaty_permission_gate.dart';
export 'src/floaty_proxy_stream.dart' show FloatyProxyStream, StreamKey;
export 'src/floaty_scope.dart';
export 'src/widget_to_icon_source.dart' show widgetToIconSource;
export 'src/widgets/floaty_bubble.dart';
export 'src/widgets/floaty_simple_panel.dart';
