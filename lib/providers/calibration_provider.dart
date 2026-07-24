import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../data/models/calibration_entry.dart';
import '../data/local/database_helper.dart';
import 'ble_provider.dart';

class CalibrationNotifier extends StateNotifier<AsyncValue<List<CalibrationEntry>>> {
  final Ref _ref;

  CalibrationNotifier(this._ref) : super(const AsyncValue.loading()) {
    loadCalibrations();
  }

  Future<void> loadCalibrations() async {
    try {
      final entries = await DatabaseHelper.instance.getAllCalibrations();
      state = AsyncValue.data(entries);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<bool> addCalibrationEntry(double referenceValue) async {
    try {
      final bleState = _ref.read(bleProvider);
      final currentDeviceValue = bleState.latestReading?.glucoseEstimate ?? 115.0;

      final entry = CalibrationEntry(
        id: const Uuid().v4(),
        timestamp: DateTime.now(),
        referenceValue: referenceValue,
        pairedDeviceReading: currentDeviceValue,
        errorDelta: referenceValue - currentDeviceValue,
        isSynced: false,
      );

      await DatabaseHelper.instance.insertCalibration(entry);
      await loadCalibrations();
      return true;
    } catch (e) {
      return false;
    }
  }
}

final calibrationProvider = StateNotifierProvider<CalibrationNotifier, AsyncValue<List<CalibrationEntry>>>((ref) {
  return CalibrationNotifier(ref);
});
