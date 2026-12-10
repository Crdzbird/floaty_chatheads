import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:flutter/widgets.dart';

/// Runs [child] as an overlay whose collapsed iOS bubble shows the first
/// letter of [label].
void runOverlay(Widget child, String label) =>
    FloatyOverlayApp.run(child, bubble: FloatyBubble(label: label));
