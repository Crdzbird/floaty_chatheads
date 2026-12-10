import 'dart:async';

import 'package:floaty_chatheads/testing.dart';
import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';

/// Fake platform whose `showChatHead` waits for [release] and counts calls.
class SlowShowPlatform extends FakeFloatyPlatform {
  /// Completes to let the pending show finish.
  final Completer<void> release = Completer<void>();

  /// Number of `showChatHead` calls.
  int shows = 0;

  @override
  Future<void> showChatHead(ChatHeadConfig config) async {
    shows++;
    await release.future;
    await super.showChatHead(config);
  }
}
