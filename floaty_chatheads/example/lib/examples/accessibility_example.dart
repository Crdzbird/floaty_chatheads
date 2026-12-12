import 'dart:async';

import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:material_ui/material_ui.dart';

import '../utils.dart';
import 'accessibility/accessibility_controls.dart';
import 'accessibility/accessibility_event_log.dart';
import 'accessibility/accessibility_guide_card.dart';
import 'accessibility/accessibility_semantics.dart';

part 'accessibility/accessibility_example_state.dart';

/// Accessibility example: demonstrates TalkBack and VoiceOver support.
///
/// Instructions for testing with TalkBack are shown on-screen. The overlay
/// uses large touch targets and semantic labels, and the chathead reads the
/// custom text of `accessibilitySemantics`.
final class AccessibilityExample extends StatefulWidget {
  /// Creates the accessibility example page.
  const factory({Key? key}) = AccessibilityExample._;

  const new _({super.key});

  @override
  State<AccessibilityExample> createState() => _AccessibilityExampleState();
}
