/// Median and 95th percentile of latency samples in milliseconds.
final class PerfStats {
  const PerfStats._(this.median, this.p95, this.count);

  /// Summarises [samples].
  factory PerfStats.of(List<double> samples) {
    final sorted = [...samples]..sort();
    return PerfStats._(_at(sorted, 0.5), _at(sorted, 0.95), sorted.length);
  }

  /// Median sample.
  final double median;

  /// 95th percentile sample.
  final double p95;

  /// Number of samples.
  final int count;

  static double _at(List<double> sorted, double quantile) {
    if (sorted.isEmpty) return double.nan;
    return sorted[((sorted.length - 1) * quantile).round()];
  }

  /// JSON form written to the benchmark report.
  Map<String, Object> toJson() => {
    'median_ms': double.parse(median.toStringAsFixed(1)),
    'p95_ms': double.parse(p95.toStringAsFixed(1)),
    'n': count,
  };
}
