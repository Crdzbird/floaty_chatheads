import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:floaty_chatheads_example/perf/perf_overlay.dart';

import 'perf_icon_counter.dart';
import 'perf_inbox.dart';
import 'perf_stats.dart';

/// The measurements recorded by the benchmark, one method per metric.
final class PerfScenarios {
  PerfScenarios._();

  static const _settle = Duration(milliseconds: 400);

  /// Shows the perf overlay and returns how long `Floaty.show` took.
  static Future<double> show({
    String entryPoint = 'perfOverlayMain',
    bool animatedIcon = false,
  }) async {
    final stopwatch = Stopwatch()..start();
    await Floaty.showWith(
      FloatyOptions(
        entryPoint: entryPoint,
        entryPointLibrary: PerfOverlayEcho.library,
        icon: FloatyIconOptions(
          builder: animatedIcon ? PerfIconCounter.build : null,
          animate: animatedIcon,
        ),
      ),
    );
    return stopwatch.elapsedMicroseconds / 1000;
  }

  /// Closes the overlay and waits until the native side reports it gone.
  static Future<void> close() async {
    await Floaty.close();
    for (var i = 0; i < 60 && await Floaty.isActive(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    await Future<void>.delayed(_settle);
  }

  /// Time from `Floaty.show` to its return after a close. With [cold],
  /// the entry point alternates so every show needs a new engine.
  static Future<PerfStats> reshow(int runs, {required bool cold}) async {
    final samples = <double>[];
    for (var i = 0; i < runs; i++) {
      final alt = cold && i.isOdd;
      samples.add(
        await show(entryPoint: alt ? 'perfOverlayAltMain' : 'perfOverlayMain'),
      );
      await close();
    }
    return PerfStats.of(samples);
  }

  /// Round trip of a [bytes]-long payload to the overlay and back.
  static Future<PerfStats> roundTrip(int bytes, int runs) async {
    final payload = 'x' * bytes;
    final samples = <double>[];
    for (var i = 0; i < runs; i++) {
      final message = {'perf': 'echo', 'id': i, 'payload': payload};
      samples.add(await PerfInbox.time('echo:$i', () => Floaty.send(message)));
    }
    return PerfStats.of(samples);
  }

  /// Time from `Floaty.expand` until the overlay reports it expanded, and
  /// the same for collapse.
  static Future<Map<String, PerfStats>> expandCollapse(int runs) async {
    final expand = <double>[];
    final collapse = <double>[];
    for (var i = 0; i < runs; i++) {
      expand.add(await PerfInbox.time('expanded', Floaty.expand));
      await Future<void>.delayed(_settle);
      collapse.add(await PerfInbox.time('collapsed', Floaty.collapse));
      await Future<void>.delayed(_settle);
    }
    return {'expand': PerfStats.of(expand), 'collapse': PerfStats.of(collapse)};
  }

  /// Icon frames sent per second, then frames still sent after the
  /// overlay closes itself while nothing listens to `Floaty.onClosed`.
  static Future<Map<String, num>> iconFrames() async {
    final first = await show(animatedIcon: true);
    PerfIconCounter.reset();
    await Future<void>.delayed(const Duration(seconds: 3));
    final perSecond = PerfIconCounter.count / 3;
    await Floaty.send({
      'perf': 'close',
    }).timeout(const Duration(seconds: 2), onTimeout: () {});
    await Future<void>.delayed(const Duration(seconds: 1));
    PerfIconCounter.reset();
    await Future<void>.delayed(const Duration(seconds: 2));
    return {
      'first_show_ms': double.parse(first.toStringAsFixed(1)),
      'icon_frames_per_second': double.parse(perSecond.toStringAsFixed(1)),
      'icon_frames_after_overlay_closed_2s': PerfIconCounter.count,
    };
  }
}
