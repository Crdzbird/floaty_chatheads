import 'package:material_ui/material_ui.dart';

import 'gallery/gallery_page.dart';
import 'overlays/overlays.dart';
import 'overlays/run_overlay.dart';

void main() => runApp(const MaterialApp(home: GalleryPage()));

@pragma('vm:entry-point')
void overlayMain() => runOverlay(const OverlayContent(), 'Basic');

@pragma('vm:entry-point')
void messengerOverlayMain() =>
    runOverlay(const MessengerOverlay(), 'Messenger');

@pragma('vm:entry-point')
void miniPlayerOverlayMain() =>
    runOverlay(const MiniPlayerOverlay(), 'Mini Player');

@pragma('vm:entry-point')
void quickActionOverlayMain() =>
    runOverlay(const QuickActionOverlay(), 'Quick Action');

@pragma('vm:entry-point')
void counterOverlayMain() =>
    runOverlay(const NotificationCounterOverlay(), 'Notification Counter');

@pragma('vm:entry-point')
void timerOverlayMain() => runOverlay(const TimerOverlay(), 'Timer');

@pragma('vm:entry-point')
void multiChatOverlayMain() =>
    runOverlay(const MultiChatOverlay(), 'Multi Chat');

@pragma('vm:entry-point')
void dashboardOverlayMain() =>
    runOverlay(const DashboardOverlay(), 'Dashboard');

@pragma('vm:entry-point')
void messengerFullscreenOverlayMain() =>
    runOverlay(const MessengerFullscreenOverlay(), 'Messenger Fullscreen');

@pragma('vm:entry-point')
void featuresOverlayMain() =>
    runOverlay(const FeaturesShowcaseOverlay(), 'Features Showcase');

@pragma('vm:entry-point')
void themedOverlayMain() => runOverlay(const ThemedOverlay(), 'Themed');

@pragma('vm:entry-point')
void mapOverlayMain() => runOverlay(const MapOverlay(), 'Map');

@pragma('vm:entry-point')
void accessibilityOverlayMain() =>
    runOverlay(const AccessibilityOverlay(), 'Accessibility');

@pragma('vm:entry-point')
void survivalOverlayMain() => runOverlay(const SurvivalOverlay(), 'Survival');

@pragma('vm:entry-point')
void todoSurvivalOverlayMain() =>
    runOverlay(const TodoSurvivalOverlay(), 'Todo Survival');

@pragma('vm:entry-point')
void gpsStreamOverlayMain() =>
    runOverlay(const GpsStreamOverlay(), 'Gps Stream');

@pragma('vm:entry-point')
void sensorStreamOverlayMain() =>
    runOverlay(const SensorStreamOverlay(), 'Sensor Stream');

@pragma('vm:entry-point')
void autoLaunchOverlayMain() =>
    runOverlay(const AutoLaunchOverlay(), 'Auto Launch');

@pragma('vm:entry-point')
void widgetIconOverlayMain() =>
    runOverlay(const WidgetIconOverlay(), 'Widget Icon');

@pragma('vm:entry-point')
void panelAnchorOverlayMain() =>
    runOverlay(const PanelAnchorOverlay(), 'Panel Anchor');
