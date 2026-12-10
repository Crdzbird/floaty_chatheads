import 'dart:async';

import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:material_ui/material_ui.dart';

import 'multi_chat/multi_chat_card_body.dart';

part 'multi_chat/multi_chat_overlay_state.dart';

/// Overlay for the multi-chathead example.
///
/// Switches content based on which chathead bubble is active.
/// Each bubble ID maps to a different color and greeting.
final class MultiChatOverlay extends StatefulWidget {
  /// Creates the multi-chat overlay.
  const factory({Key? key}) = MultiChatOverlay._;

  const new _({super.key});

  @override
  State<MultiChatOverlay> createState() => _MultiChatOverlayState();
}
