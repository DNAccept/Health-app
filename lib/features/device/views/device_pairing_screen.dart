import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import '../../../core/constants/ble_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../providers/ble_provider.dart';

class DevicePairingScreen extends ConsumerWidget {
  const DevicePairingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bleState = ref.watch(bleProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Device Pairing & BLE"),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // --- Mode Switcher Card ---
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppTheme.cardBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFF334155)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            bleState.isMockMode ? "Mock BLE Simulator Active" : "Hardware BLE Scan Active",
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                          const Gap(4),
                          Text(
                            bleState.isMockMode
                                ? "Generating simulated PPG, temp & glucose data stream."
                                ? "Scanning for nearby ESP32-C3 GATT wrist devices.",
                            style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: bleState.isMockMode,
                      activeColor: AppTheme.accentPurple,
                      onChanged: (val) {
                        ref.read(bleProvider.notifier).toggleMockMode(val);
                      },
                    ),
                  ],
                ),
              ),
              const Gap(24),

              // --- Device Info / Status ---
              Text(
                "Connected Device Details",
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 16),
              ),
              const Gap(12),

              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.cardBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: bleState.isMockMode ? AppTheme.accentPurple : AppTheme.primaryCyan,
                    width: 1.5,
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: (bleState.isMockMode ? AppTheme.accentPurple : AppTheme.primaryCyan).withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            bleState.isMockMode ? Icons.sim_card_outlined : Icons.watch,
                            color: bleState.isMockMode ? AppTheme.accentPurple : AppTheme.primaryCyan,
                            size: 28,
                          ),
                        ),
                        const Gap(16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                bleState.isMockMode
                                    ? "ESP32-C3 Wristband (Simulated)"
                                    : (bleState.bleService.connectedDevice?.platformName ?? "ESP32-C3 Glucose Monitor"),
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              const Gap(4),
                              Text(
                                "GATT Service: ${BleConstants.glucoseServiceUuid.substring(0, 8)}...",
                                style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppTheme.inRange.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            "CONNECTED",
                            style: TextStyle(
                              color: AppTheme.inRange,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                        )
                      ],
                    ),
                  ],
                ),
              ),
              const Gap(24),

              // --- Hardware Scan Control Button (If physical BLE mode is toggled) ---
              if (!bleState.isMockMode) ...[
                SizedBox(
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () => ref.read(bleProvider.notifier).startScan(),
                    icon: const Icon(Icons.search),
                    label: const Text("Scan for Bluetooth LE Devices"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryCyan,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ),
                const Gap(16),
                Text(
                  bleState.statusMessage,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
