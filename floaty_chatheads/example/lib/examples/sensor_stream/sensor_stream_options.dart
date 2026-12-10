import 'package:floaty_chatheads/floaty_chatheads.dart';

/// How the sensor stream example shows its chathead.
const sensorStreamOptions = FloatyOptions(
  entryPoint: 'sensorStreamOverlayMain',
  assets: ChatHeadAssets(
    icon: IconSource.asset('assets/showcase_bubble.png'),
    closeIcon: IconSource.asset('assets/showcase_close.png'),
    closeBackground: IconSource.asset('assets/showcase_close_bg.png'),
  ),
  notification: NotificationConfig(title: 'Sensor Monitor'),
  snap: SnapConfig(edge: SnapEdge.both),
  contentWidth: 240,
  contentHeight: 260,
);
