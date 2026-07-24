import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/glucose_formatter.dart';
import '../../../providers/ble_provider.dart';
import '../../../providers/glucose_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bleState = ref.watch(bleProvider);
    final reading = bleState.latestReading;
    final glucoseValue = reading?.glucoseEstimate ?? 118.0;
    final statusColor = AppTheme.getStatusColor(glucoseValue);
    final statusText = GlucoseFormatter.getStatusText(glucoseValue);
    final trendArrow = GlucoseFormatter.getTrendArrow(reading?.trend ?? TrendDirection.stable);
    final trendLabel = GlucoseFormatter.getTrendLabel(reading?.trend ?? TrendDirection.stable);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // --- Header Bar ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Glucose Monitor",
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppTheme.textSecondary,
                            ),
                      ),
                      Text(
                        "Live Estimation",
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: bleState.isMockMode
                          ? AppTheme.accentPurple.withOpacity(0.2)
                          : AppTheme.primaryCyan.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: bleState.isMockMode ? AppTheme.accentPurple : AppTheme.primaryCyan,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          bleState.isMockMode ? Icons.sim_card_outlined : Icons.bluetooth,
                          size: 14,
                          color: bleState.isMockMode ? AppTheme.accentPurple : AppTheme.primaryCyan,
                        ),
                        const Gap(6),
                        Text(
                          bleState.isMockMode ? "SIMULATOR" : "ESP32 BLE",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: bleState.isMockMode ? AppTheme.accentPurple : AppTheme.primaryCyan,
                          ),
                        ),
                      ],
                    ),
                  )
                ],
              ),
              const Gap(24),

              // --- Low / High Alert Banner if applicable ---
              if (glucoseValue < 70 || glucoseValue > 180) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: statusColor, width: 1.5),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.warning_amber_rounded, color: statusColor, size: 28),
                      const Gap(12),
                      Expanded(
                        child: Text(
                          glucoseValue < 70
                              ? "Glucose below target range (70 mg/dL). Consider intake."
                              : "Glucose elevated above target range (180 mg/dL).",
                          style: TextStyle(color: statusColor, fontWeight: FontWeight.w600),
                        ),
                      )
                    ],
                  ),
                ),
                const Gap(20),
              ],

              // --- Main Live Reading Hero Tile ---
              Center(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
                  decoration: BoxDecoration(
                    color: AppTheme.cardBg,
                    borderRadius: BorderRadius.circular(32),
                    border: Border.all(color: statusColor.withOpacity(0.4), width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: statusColor.withOpacity(0.12),
                        blurRadius: 30,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Status Badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          statusText.toUpperCase(),
                          style: TextStyle(
                            color: statusColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                      const Gap(16),

                      // Large Glucose Value & Trend Arrow
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            GlucoseFormatter.formatValue(glucoseValue, GlucoseUnit.mgDl),
                            style: Theme.of(context).textTheme.displayLarge?.copyWith(
                                  color: statusColor,
                                  height: 1.0,
                                ),
                          ),
                          const Gap(8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                trendArrow,
                                style: TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w900,
                                  color: statusColor,
                                ),
                              ),
                              Text(
                                "mg/dL",
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const Gap(12),
                      Text(
                        "Trend: $trendLabel",
                        style: TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Gap(8),
                      Text(
                        reading != null
                            ? "Last updated: ${GlucoseFormatter.formatTimestamp(reading.timestamp)}"
                            : "Connecting stream...",
                        style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                ),
              ),
              const Gap(24),

              // --- Sensor Telemetry Grid (Confidence, HR, Skin Temp, Motion) ---
              Text(
                "Wrist Sensor Telemetry",
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 16),
              ),
              const Gap(12),
              Row(
                children: [
                  Expanded(
                    child: _TelemetryCard(
                      icon: Icons.graphic_eq,
                      iconColor: AppTheme.primaryCyan,
                      label: "Signal Quality",
                      value: "${((reading?.confidence ?? 0.95) * 100).round()}%",
                      subtext: "PPG Quality",
                    ),
                  ),
                  const Gap(12),
                  Expanded(
                    child: _TelemetryCard(
                      icon: Icons.favorite,
                      iconColor: Colors.pinkAccent,
                      label: "Heart Rate",
                      value: "${reading?.heartRate ?? 72}",
                      subtext: "BPM",
                    ),
                  ),
                ],
              ),
              const Gap(12),
              Row(
                children: [
                  Expanded(
                    child: _TelemetryCard(
                      icon: Icons.thermostat,
                      iconColor: Colors.orangeAccent,
                      label: "Skin Temp",
                      value: "${reading?.skinTemp ?? 34.2}°C",
                      subtext: "Surface Temp",
                    ),
                  ),
                  const Gap(12),
                  Expanded(
                    child: _TelemetryCard(
                      icon: reading?.motionFlag == true ? Icons.directions_run : Icons.accessibility_new,
                      iconColor: reading?.motionFlag == true ? AppTheme.lowGlucose : AppTheme.inRange,
                      label: "Motion State",
                      value: reading?.motionFlag == true ? "Active" : "Stable",
                      subtext: "Artifact Filter",
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TelemetryCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final String subtext;

  const _TelemetryCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.subtext,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF334155), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 20),
              const Gap(8),
              Text(
                label,
                style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
              ),
            ],
          ),
          const Gap(10),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          Text(
            subtext,
            style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }
}
