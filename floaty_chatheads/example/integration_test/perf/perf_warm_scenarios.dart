import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:floaty_chatheads_example/perf/perf_overlay.dart';

import 'perf_icon_counter.dart';
import 'perf_scenarios.dart';
import 'perf_stats.dart';

/// Measurements for the 3.1.0 opt-in speed-ups: prewarmed engines and
/// natively looped icons.
final class PerfWarmScenarios {
  PerfWarmScenarios._();

  /// Time from `Floaty.show` to its return when `Floaty.prewarm` started
  /// the engine beforehand. Entry points alternate, so no engine is
  /// reused from the previous run.
  static Future<PerfStats> prewarmedShow(int runs) async {
    final samples = <double>[];
    for (var i = 0; i < runs; i++) {
      final entryPoint = i.isOdd ? 'perfOverlayAltMain' : 'perfOverlayMain';
      await Floaty.prewarm(
        entryPoint: entryPoint,
        entryPointLibrary: PerfOverlayEcho.library,
      );
      await Future<void>.delayed(const Duration(milliseconds: 800));
      samples.add(await PerfScenarios.show(entryPoint: entryPoint));
      await PerfScenarios.close();
    }
    return PerfStats.of(samples);
  }

  /// Icon frames rendered per second with `iconAnimationLoop`, once the
  /// single cycle has been rendered and handed to native code.
  static Future<double> loopedIconFrames() async {
    await Floaty.showWith(
      FloatyOptions(
        entryPoint: 'perfOverlayMain',
        entryPointLibrary: PerfOverlayEcho.library,
        icon: FloatyIconOptions(
          builder: PerfIconCounter.build,
          animate: true,
          loop: true,
        ),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    PerfIconCounter.reset();
    await Future<void>.delayed(const Duration(seconds: 3));
    final perSecond = PerfIconCounter.count / 3;
    await PerfScenarios.close();
    return double.parse(perSecond.toStringAsFixed(1));
  }
}
