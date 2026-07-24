import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import '../../../core/theme/app_theme.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _useMmolL = false;
  bool _hapticAlerts = true;
  double _lowThreshold = 70;
  double _highThreshold = 180;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Settings & Privacy"),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // --- Section: Threshold Alerts ---
            _SectionHeader(title: "Glucose Alert Thresholds"),
            const Gap(10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.cardBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFF334155)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Low Glucose Threshold", style: TextStyle(fontWeight: FontWeight.w600)),
                      Text("${_lowThreshold.round()} mg/dL", style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.lowGlucose)),
                    ],
                  ),
                  Slider(
                    value: _lowThreshold,
                    min: 50,
                    max: 90,
                    divisions: 8,
                    activeColor: AppTheme.lowGlucose,
                    onChanged: (val) => setState(() => _lowThreshold = val),
                  ),
                  const Divider(color: Color(0xFF334155)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("High Glucose Threshold", style: TextStyle(fontWeight: FontWeight.w600)),
                      Text("${_highThreshold.round()} mg/dL", style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.highGlucose)),
                    ],
                  ),
                  Slider(
                    value: _highThreshold,
                    min: 140,
                    max: 260,
                    divisions: 12,
                    activeColor: AppTheme.highGlucose,
                    onChanged: (val) => setState(() => _highThreshold = val),
                  ),
                  const Divider(color: Color(0xFF334155)),
                  SwitchListTile(
                    title: const Text("Haptic & Sound Alerts", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                    subtitle: const Text("Vibrate when crossing target bounds", style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                    value: _hapticAlerts,
                    activeColor: AppTheme.primaryCyan,
                    onChanged: (val) => setState(() => _hapticAlerts = val),
                  ),
                ],
              ),
            ),
            const Gap(24),

            // --- Section: Preference ---
            _SectionHeader(title: "Display Preferences"),
            const Gap(10),
            Container(
              decoration: BoxDecoration(
                color: AppTheme.cardBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFF334155)),
              ),
              child: SwitchListTile(
                title: const Text("Use mmol/L Units", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                subtitle: const Text("Default is mg/dL", style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                value: _useMmolL,
                activeColor: AppTheme.primaryCyan,
                onChanged: (val) => setState(() => _useMmolL = val),
              ),
            ),
            const Gap(24),

            // --- Section: Privacy & Ethics ---
            _SectionHeader(title: "Data Ethics & Privacy"),
            const Gap(10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.cardBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFF334155)),
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.download, color: AppTheme.primaryCyan),
                    title: const Text("Export Local Time-Series Data", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                    subtitle: const Text("Export CSV for clinical evaluation", style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Exporting history dataset to CSV...")),
                      );
                    },
                  ),
                  const Divider(color: Color(0xFF334155)),
                  ListTile(
                    leading: const Icon(Icons.delete_forever, color: AppTheme.highGlucose),
                    title: const Text("Clear Local & Cloud Data", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.highGlucose)),
                    subtitle: const Text("Permanently delete stored readings", style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Data wipe requires user confirmation.")),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 15),
    );
  }
}
