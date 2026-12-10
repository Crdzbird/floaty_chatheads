import 'package:floaty_chatheads/src/chatheads/floaty_closed_events.dart';
import 'package:floaty_chatheads/src/chatheads/floaty_icon_animation.dart';

/// Stops any icon animation and detaches the main-app close handler, so
/// each test starts from a clean `Floaty`.
void resetFloaty() {
  FloatyIconAnimation.dispose();
  FloatyClosedEvents.reset();
}
