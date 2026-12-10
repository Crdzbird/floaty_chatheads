import 'dart:async';

import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:flutter/material.dart';

import 'quick_action/quick_action_log_entry.dart';
import 'quick_action/quick_action_page.dart';

part 'quick_action/quick_action_example_state.dart';

/// Quick-action overlay example: floating action buttons send action names
/// back to the main app for logging.
///
/// Listens to [Floaty.onData] so incoming actions accumulate into a log
/// list, newest first.
final class QuickActionExample extends StatefulWidget {
  /// Creates the quick-action example page.
  const factory QuickActionExample({Key? key}) = QuickActionExample._;

  const QuickActionExample._({super.key});

  @override
  State<QuickActionExample> createState() => _QuickActionExampleState();
}
