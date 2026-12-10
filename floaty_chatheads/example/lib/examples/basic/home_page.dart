import 'dart:async';

import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:material_ui/material_ui.dart';

import 'basic_controls.dart';
import 'received_header.dart';
import 'received_list.dart';

part 'home_page_state.dart';

/// Basic example: shows and closes the chathead, sends data both ways and
/// lists the messages received from the overlay. The overlay engine is
/// warmed up when the page opens, so Show skips engine startup.
final class HomePage extends StatefulWidget {
  /// Creates the basic example page.
  const factory({Key? key}) = HomePage._;

  const new _({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}
