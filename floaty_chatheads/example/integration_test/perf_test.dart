import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'perf/perf_inbox.dart';
import 'perf/perf_scenarios.dart';
import 'perf/perf_warm_scenarios.dart';

/// Latency benchmark. Run in profile mode on a device that already has
/// the overlay permission:
///
/// flutter drive --profile --driver=test_driver/integration_test.dart
/// --target=integration_test/perf_test.dart
///
/// The results land in build/integration_response_data.json.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('perf baseline', (tester) async {
    await tester.pumpWidget(const SizedBox());
    PerfInbox.start();
    final icon = await PerfScenarios.iconFrames();
    final coldShow = await PerfScenarios.reshow(20, cold: true);
    final warmShow = await PerfScenarios.reshow(20, cold: false);
    final prewarmed = await PerfWarmScenarios.prewarmedShow(10);
    final loopedIcon = await PerfWarmScenarios.loopedIconFrames();
    await PerfScenarios.show();
    final small = await PerfScenarios.roundTrip(1024, 20);
    final large = await PerfScenarios.roundTrip(100 * 1024, 20);
    final panel = await PerfScenarios.expandCollapse(10);
    await PerfScenarios.close();
    await PerfInbox.stop();
    binding.reportData = {
      'platform': Platform.operatingSystem,
      'cold_show': coldShow.toJson(),
      'warm_show': warmShow.toJson(),
      'prewarmed_show': prewarmed.toJson(),
      'icon_frames_per_second_looped': loopedIcon,
      'round_trip_1kb': small.toJson(),
      'round_trip_100kb': large.toJson(),
      'expand': panel['expand']!.toJson(),
      'collapse': panel['collapse']!.toJson(),
      ...icon,
    };
  });
}
