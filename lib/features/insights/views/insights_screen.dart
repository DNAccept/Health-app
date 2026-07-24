import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import '../../../core/theme/app_theme.dart';
import '../../../providers/insights_provider.dart';

class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final insights = ref.watch(insightsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Glucose Insights & Analytics"),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // --- Cloud Insights Badge Banner ---
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.accentPurple.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.accentPurple.withOpacity(0.4)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.cloud_done, color: AppTheme.accentPurple, size: 24),
                    Gap(12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Cloud Pattern Inference Engine",
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          Text(
                            "Long-term trend analysis & multi-day pattern calculations",
                            style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Gap(24),

              // --- Time In Range (TIR) Primary Card ---
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.cardBg,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFF334155)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Time In Range (TIR)",
                          style: TextStyle(fontSize: 16, FontWeight.bold),
                        ),
                        Text(
                          "${insights.timeInRangePercent.round()}%",
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            color: AppTheme.inRange,
                          ),
                        ),
                      ],
                    ),
                    const Gap(8),
                    const Text(
                      "Target range: 70 - 180 mg/dL (Goal: >70%)",
                      style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                    ),
                    const Gap(16),

                    // Multi-segmented Progress Bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: SizedBox(
                        height: 16,
                        child: Row(
                          children: [
                            if (insights.timeLowPercent > 0)
                              Expanded(
                                flex: (insights.timeLowPercent * 10).round().clamp(1, 1000),
                                child: Container(color: AppTheme.lowGlucose),
                              ),
                            if (insights.timeInRangePercent > 0)
                              Expanded(
                                flex: (insights.timeInRangePercent * 10).round().clamp(1, 1000),
                                child: Container(color: AppTheme.inRange),
                              ),
                            if (insights.timeHighPercent > 0)
                              Expanded(
                                flex: (insights.timeHighPercent * 10).round().clamp(1, 1000),
                                child: Container(color: AppTheme.highGlucose),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const Gap(16),

                    // Category Breakdown Legend
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _LegendTile(
                          label: "Low (<70)",
                          percent: "${insights.timeLowPercent.round()}%",
                          color: AppTheme.lowGlucose,
                        ),
                        _LegendTile(
                          label: "In Range (70-180)",
                          percent: "${insights.timeInRangePercent.round()}%",
                          color: AppTheme.inRange,
                        ),
                        _LegendTile(
                          label: "High (>180)",
                          percent: "${insights.timeHighPercent.round()}%",
                          color: AppTheme.highGlucose,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Gap(20),

              // --- Analytics Grid (eA1c & Variability CV%) ---
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppTheme.cardBg,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFF334155)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.analytics, color: AppTheme.primaryCyan, size: 20),
                              Gap(8),
                              Text("Est. HbA1c", style: TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
                            ],
                          ),
                          const Gap(12),
                          Text(
                            "${insights.estimatedHbA1c.toStringAsFixed(1)}%",
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          const Gap(4),
                          const Text("Based on avg glucose", style: TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                        ],
                      ),
                    ),
                  ),
                  const Gap(14),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppTheme.cardBg,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFF334155)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.show_chart, color: Colors.orangeAccent, size: 20),
                              Gap(8),
                              Text("Variability (CV)", style: TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
                            ],
                          ),
                          const Gap(12),
                          Text(
                            "${insights.glucoseVariability.toStringAsFixed(1)}%",
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: insights.glucoseVariability <= 36 ? AppTheme.inRange : AppTheme.highGlucose,
                            ),
                          ),
                          const Gap(4),
                          Text(
                            insights.glucoseVariability <= 36 ? "Target Stable (≤36%)" : "High Fluctuation",
                            style: TextStyle(
                              fontSize: 11,
                              color: insights.glucoseVariability <= 36 ? AppTheme.inRange : AppTheme.highGlucose,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const Gap(20),

              // --- Sample Size & Calculation Metadata Card ---
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFF334155)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Data Pool: ${insights.totalReadings} readings",
                      style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                    ),
                    Text(
                      "Updated: Just Now",
                      style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LegendTile extends StatelessWidget {
  final String label;
  final String percent;
  final Color color;

  const _LegendTile({
    required this.label,
    required this.percent,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
            const Gap(6),
            Text(percent, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: color)),
          ],
        ),
        const Gap(2),
        Text(label, style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
      ],
    );
  }
}
