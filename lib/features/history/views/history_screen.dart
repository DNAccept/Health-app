import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/glucose_formatter.dart';
import '../../../providers/calibration_provider.dart';
import '../../../providers/glucose_provider.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final glucoseState = ref.watch(glucoseProvider);
    final calibrationsAsync = ref.watch(calibrationProvider);
    final readings = glucoseState.readings;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Glucose History"),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // --- Time Frame Filter Buttons ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _FilterChip(
                    label: "1H",
                    isSelected: glucoseState.selectedTimeFrame == TimeFrame.oneHour,
                    onTap: () => ref.read(glucoseProvider.notifier).setTimeFrame(TimeFrame.oneHour),
                  ),
                  _FilterChip(
                    label: "24H",
                    isSelected: glucoseState.selectedTimeFrame == TimeFrame.twentyFourHours,
                    onTap: () => ref.read(glucoseProvider.notifier).setTimeFrame(TimeFrame.twentyFourHours),
                  ),
                  _FilterChip(
                    label: "7D",
                    isSelected: glucoseState.selectedTimeFrame == TimeFrame.sevenDays,
                    onTap: () => ref.read(glucoseProvider.notifier).setTimeFrame(TimeFrame.sevenDays),
                  ),
                  _FilterChip(
                    label: "30D",
                    isSelected: glucoseState.selectedTimeFrame == TimeFrame.thirtyDays,
                    onTap: () => ref.read(glucoseProvider.notifier).setTimeFrame(TimeFrame.thirtyDays),
                  ),
                ],
              ),
              const Gap(16),

              // --- Time Series Chart Box ---
              Expanded(
                child: Container(
                  padding: const EdgeInsets.only(top: 20, right: 20, left: 10, bottom: 10),
                  decoration: BoxDecoration(
                    color: AppTheme.cardBg,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFF334155)),
                  ),
                  child: glucoseState.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : readings.isEmpty
                          ? const Center(
                              child: Text(
                                "No glucose readings recorded for this range.",
                                style: TextStyle(color: AppTheme.textSecondary),
                              ),
                            )
                          : LineChart(
                              _buildChartData(readings, calibrationsAsync.asData?.value ?? []),
                            ),
                ),
              ),
              const Gap(16),

              // --- Quick Stats Cards ---
              if (readings.isNotEmpty) _buildStatsRow(readings),
            ],
          ),
        ),
      ),
    );
  }

  LineChartData _buildChartData(readings, calibrations) {
    // Sort readings by timestamp ascending for charting
    final sortedReadings = List.of(readings)..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    final spots = <FlSpot>[];
    for (int i = 0; i < sortedReadings.length; i++) {
      spots.add(FlSpot(i.toDouble(), sortedReadings[i].glucoseEstimate));
    }

    return LineChartData(
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        horizontalInterval: 40,
        getDrawingHorizontalLine: (value) {
          if (value == 70 || value == 180) {
            return FlLine(
              color: AppTheme.inRange.withOpacity(0.4),
              strokeWidth: 1.5,
              dashArray: [5, 5],
            );
          }
          return FlLine(
            color: const Color(0xFF334155).withOpacity(0.5),
            strokeWidth: 1,
          );
        },
      ),
      titlesData: FlTitlesData(
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: 40,
            reservedSize: 36,
            getTitlesWidget: (val, meta) {
              return Text(
                val.toInt().toString(),
                style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11),
              );
            },
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 24,
            interval: (sortedReadings.length / 5).clamp(1, 100).toDouble(),
            getTitlesWidget: (val, meta) {
              final idx = val.toInt();
              if (idx >= 0 && idx < sortedReadings.length) {
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    DateFormat('HH:mm').format(sortedReadings[idx].timestamp),
                    style: const TextStyle(color: AppTheme.textSecondary, fontSize: 10),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
      borderData: FlBorderData(show: false),
      minY: 40,
      maxY: 280,
      lineBarsData: [
        LineChartBarData(
          spots: spots,
          isCurved: true,
          barWidth: 3,
          color: AppTheme.primaryCyan,
          isStrokeCapRound: true,
          dotData: FlDotData(
            show: sortedReadings.length < 30,
            getDotPainter: (spot, percent, barData, index) {
              final color = AppTheme.getStatusColor(spot.y);
              return FlDotCirclePainter(
                radius: 3,
                color: color,
                strokeWidth: 1,
                strokeColor: Colors.white,
              );
            },
          ),
          belowBarData: BarAreaData(
            show: true,
            color: AppTheme.primaryCyan.withOpacity(0.1),
          ),
        ),
      ],
      lineTouchData: LineTouchData(
        touchTooltipData: LineTouchTooltipData(
          getTooltipItems: (touchedSpots) {
            return touchedSpots.map((spot) {
              final idx = spot.spotIndex;
              if (idx >= 0 && idx < sortedReadings.length) {
                final r = sortedReadings[idx];
                return LineTooltipItem(
                  "${r.glucoseEstimate.round()} mg/dL\n",
                  const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  children: [
                    TextSpan(
                      text: DateFormat('MMM d, HH:mm').format(r.timestamp),
                      style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11),
                    ),
                  ],
                );
              }
              return null;
            }).toList();
          },
        ),
      ),
    );
  }

  Widget _buildStatsRow(readings) {
    final values = readings.map((r) => r.glucoseEstimate).toList();
    final double avg = values.reduce((a, b) => a + b) / values.length;
    final double min = values.reduce((a, b) => a < b ? a : b);
    final double max = values.reduce((a, b) => a > b ? a : b);

    return Row(
      children: [
        Expanded(
          child: _StatBox(
            label: "Average",
            value: "${avg.round()} mg/dL",
            valueColor: AppTheme.textPrimary,
          ),
        ),
        const Gap(10),
        Expanded(
          child: _StatBox(
            label: "Min",
            value: "${min.round()} mg/dL",
            valueColor: AppTheme.getStatusColor(min),
          ),
        ),
        const Gap(10),
        Expanded(
          child: _StatBox(
            label: "Max",
            value: "${max.round()} mg/dL",
            valueColor: AppTheme.getStatusColor(max),
          ),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryCyan : AppTheme.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppTheme.primaryCyan : const Color(0xFF334155),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.black : AppTheme.textSecondary,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _StatBox({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
          const Gap(4),
          Text(
            value,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: valueColor),
          ),
        ],
      ),
    );
  }
}
