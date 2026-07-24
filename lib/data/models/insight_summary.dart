class InsightSummary {
  final double timeInRangePercent; // 0 - 100%
  final double timeLowPercent;     // < 70 mg/dL %
  final double timeHighPercent;    // > 180 mg/dL %
  final double averageGlucose;     // mg/dL
  final double glucoseVariability; // Coefficient of Variation CV%
  final double estimatedHbA1c;     // %
  final int totalReadings;
  final DateTime generatedAt;

  InsightSummary({
    required this.timeInRangePercent,
    required this.timeLowPercent,
    required this.timeHighPercent,
    required this.averageGlucose,
    required this.glucoseVariability,
    required this.estimatedHbA1c,
    required this.totalReadings,
    required this.generatedAt,
  });

  factory InsightSummary.fromReadings(List<double> values) {
    if (values.isEmpty) {
      return InsightSummary(
        timeInRangePercent: 0,
        timeLowPercent: 0,
        timeHighPercent: 0,
        averageGlucose: 0,
        glucoseVariability: 0,
        estimatedHbA1c: 0,
        totalReadings: 0,
        generatedAt: DateTime.now(),
      );
    }

    int inRangeCount = 0;
    int lowCount = 0;
    int highCount = 0;
    double sum = 0;

    for (final v in values) {
      sum += v;
      if (v < 70) {
        lowCount++;
      } else if (v > 180) {
        highCount++;
      } else {
        inRangeCount++;
      }
    }

    final total = values.length;
    final avg = sum / total;

    // Standard deviation
    double varianceSum = 0;
    for (final v in values) {
      varianceSum += (v - avg) * (v - avg);
    }
    final stdDev = total > 1 ? (varianceSum / (total - 1)) : 0.0;
    final cv = avg > 0 ? (stdDev / avg) * 100 : 0.0;

    // eA1c formula: (Average Glucose + 46.7) / 28.7
    final ea1c = (avg + 46.7) / 28.7;

    return InsightSummary(
      timeInRangePercent: (inRangeCount / total) * 100,
      timeLowPercent: (lowCount / total) * 100,
      timeHighPercent: (highCount / total) * 100,
      averageGlucose: avg,
      glucoseVariability: cv,
      estimatedHbA1c: ea1c,
      totalReadings: total,
      generatedAt: DateTime.now(),
    );
  }
}
