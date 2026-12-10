import 'package:floaty_chatheads/floaty_chatheads.dart';

/// How the multi-chathead example shows its chathead.
const multiChatheadOptions = FloatyOptions(
  entryPoint: 'multiChatOverlayMain',
  assets: ChatHeadAssets.defaults(),
  notification: NotificationConfig(title: 'Multi-Chat Active'),
  contentWidth: 240,
  contentHeight: 220,
);
