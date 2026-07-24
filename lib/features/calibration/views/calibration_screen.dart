import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/glucose_formatter.dart';
import '../../../providers/ble_provider.dart';
import '../../../providers/calibration_provider.dart';

class CalibrationScreen extends ConsumerStatefulWidget {
  const CalibrationScreen({super.key});

  @override
  ConsumerState<CalibrationScreen> createState() => _CalibrationScreenState();
}

class _CalibrationScreenState extends ConsumerState<CalibrationScreen> {
  final TextEditingController _glucometerController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _glucometerController.dispose();
    super.dispose();
  }

  Future<void> _submitCalibration() async {
    if (!_formKey.currentState!.validate()) return;

    final val = double.tryParse(_glucometerController.text.trim());
    if (val == null || val < 20 || val > 600) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a valid glucometer value (20-600 mg/dL)")),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final success = await ref.read(calibrationProvider.notifier).addCalibrationEntry(val);
    setState(() => _isSubmitting = false);

    if (success && mounted) {
      _glucometerController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppTheme.inRange,
          content: Text("Calibration reference point saved & paired successfully!"),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bleState = ref.watch(bleProvider);
    final currentWristReading = bleState.latestReading?.glucoseEstimate ?? 118.0;
    final calibrationsAsync = ref.watch(calibrationProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Reference Calibration"),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // --- Header Info Box ---
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.primaryCyan.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.primaryCyan.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.biotech, color: AppTheme.primaryCyan, size: 32),
                    const Gap(14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Model Training & Recalibration",
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                          const Gap(4),
                          Text(
                            "Log reference finger-stick glucometer readings paired with your wrist device to refine model accuracy over time.",
                            style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                          ),
                        ],
                      ),
                    )
                  ],
                ),
              ),
              const Gap(24),

              // --- Log Entry Form Card ---
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.cardBg,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFF334155)),
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "New Calibration Entry",
                            style: TextStyle(fontSize: 16, FontWeight.bold),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppTheme.surfaceLight,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              "Wrist: ${currentWristReading.round()} mg/dL",
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      const Gap(16),
                      TextFormField(
                        controller: _glucometerController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        decoration: InputDecoration(
                          labelText: "Finger-stick Glucometer Value",
                          hintText: "e.g. 120",
                          suffixText: "mg/dL",
                          suffixStyle: const TextStyle(color: AppTheme.primaryCyan, fontWeight: FontWeight.bold),
                          filled: true,
                          fillColor: AppTheme.background,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(color: Color(0xFF334155)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(color: AppTheme.primaryCyan, width: 2),
                          ),
                        ),
                        validator: (val) {
                          if (val == null || val.isEmpty) return "Field required";
                          if (double.tryParse(val) == null) return "Enter valid number";
                          return null;
                        },
                      ),
                      const Gap(20),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _isSubmitting ? null : _submitCalibration,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryCyan,
                            foregroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: _isSubmitting
                              ? const CircularProgressIndicator(color: Colors.black)
                              : const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.add_task),
                                    Gap(8),
                                    Text(
                                      "Save & Pair Calibration Point",
                                      style: TextStyle(fontSize: 15, FontWeight.bold),
                                    ),
                                  ],
                                ),
                        ),
                      )
                    ],
                  ),
                ),
              ),
              const Gap(24),

              // --- Past Calibrations List ---
              Text(
                "Calibration History Set",
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 16),
              ),
              const Gap(12),
              calibrationsAsync.when(
                data: (entries) {
                  if (entries.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Text(
                          "No calibration points logged yet.\nLog your first reference reading above.",
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppTheme.textSecondary),
                        ),
                      ),
                    );
                  }

                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: entries.length,
                    separatorBuilder: (_, __) => const Gap(10),
                    itemBuilder: (context, index) {
                      final item = entries[index];
                      final isPositive = item.errorDelta >= 0;

                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppTheme.cardBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFF334155)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Glucometer: ${item.referenceValue.round()} mg/dL",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                                const Gap(4),
                                Text(
                                  "Paired Wrist: ${item.pairedDeviceReading.round()} mg/dL  •  ${GlucoseFormatter.formatDateShort(item.timestamp)}",
                                  style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: (item.errorDelta.abs() > 15
                                        ? AppTheme.highGlucose
                                        : AppTheme.inRange)
                                    .withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                "${isPositive ? '+' : ''}${item.errorDelta.round()} mg/dL",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  color: item.errorDelta.abs() > 15
                                      ? AppTheme.highGlucose
                                      : AppTheme.inRange,
                                ),
                              ),
                            )
                          ],
                        ),
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, stack) => Text("Error loading calibrations: $err"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
