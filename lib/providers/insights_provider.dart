import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/insight_summary.dart';
import 'glucose_provider.dart';

final insightsProvider = Provider<InsightSummary>((ref) {
  final glucoseState = ref.watch(glucoseProvider);
  final values = glucoseState.readings.map((r) => r.glucoseEstimate).toList();
  return InsightSummary.fromReadings(values);
});
