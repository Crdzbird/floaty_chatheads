import 'dart:async';

import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:floaty_chatheads_widgets/floaty_chatheads_widgets.dart';
import 'package:flutter/material.dart';

part 'mini_player/mini_player_overlay_state.dart';

/// Compact media-player overlay built on `FloatyMiniPlayer` from
/// `floaty_chatheads_widgets`.
///
/// Receives track info from the main app via [FloatyOverlay.onData]
/// and sends play/pause/next/prev actions back.
final class MiniPlayerOverlay extends StatefulWidget {
  /// Creates the mini player overlay.
  const factory MiniPlayerOverlay({Key? key}) = MiniPlayerOverlay._;

  const MiniPlayerOverlay._({super.key});

  @override
  State<MiniPlayerOverlay> createState() => _MiniPlayerOverlayState();
}
