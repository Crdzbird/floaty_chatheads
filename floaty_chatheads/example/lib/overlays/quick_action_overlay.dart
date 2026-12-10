import 'dart:async';

import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:flutter/material.dart';

import 'quick_action/quick_action_strip.dart';

part 'quick_action/quick_action_overlay_state.dart';

/// Vertical strip of quick-action FABs that collapse and expand on
/// chathead tap.
///
/// Sends the action name back to the main app when tapped. Listens to
/// [FloatyOverlay.onTapped] to toggle the strip.
final class QuickActionOverlay extends StatefulWidget {
  /// Creates the quick-action overlay.
  const factory QuickActionOverlay({Key? key}) = QuickActionOverlay._;

  const QuickActionOverlay._({super.key});

  @override
  State<QuickActionOverlay> createState() => _QuickActionOverlayState();
}
