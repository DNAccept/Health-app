import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/glucose_reading.dart';
import '../data/local/database_helper.dart';
import 'ble_provider.dart';

enum TimeFrame { oneHour, twentyFourHours, sevenDays, thirtyDays }

class GlucoseState {
  final List<GlucoseReading> readings;
  final TimeFrame selectedTimeFrame;
  final bool isLoading;

  GlucoseState({
    required this.readings,
    required this.selectedTimeFrame,
    required this.isLoading,
  });

  GlucoseState copyWith({
    List<GlucoseReading>? readings,
    TimeFrame? selectedTimeFrame,
    bool? isLoading,
  }) {
    return GlucoseState(
      readings: readings ?? this.readings,
      selectedTimeFrame: selectedTimeFrame ?? this.selectedTimeFrame,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class GlucoseNotifier extends StateNotifier<GlucoseState> {
  final Ref _ref;

  GlucoseNotifier(this._ref)
      : super(GlucoseState(
          readings: [],
          selectedTimeFrame: TimeFrame.twentyFourHours,
          isLoading: true,
        )) {
    loadReadings();
    _listenToBleReadings();
  }

  void _listenToBleReadings() {
    _ref.listen<BleState>(bleProvider, (previous, next) {
      if (next.latestReading != null) {
        _addNewReading(next.latestReading!);
      }
    });
  }

  void _addNewReading(GlucoseReading reading) {
    final updated = [reading, ...state.readings];
    state = state.copyWith(readings: updated);
  }

  Future<void> loadReadings() async {
    state = state.copyWith(isLoading: true);
    final now = DateTime.now();
    DateTime startTime;

    switch (state.selectedTimeFrame) {
      case TimeFrame.oneHour:
        startTime = now.subtract(const Duration(hours: 1));
        break;
      case TimeFrame.twentyFourHours:
        startTime = now.subtract(const Duration(hours: 24));
        break;
      case TimeFrame.sevenDays:
        startTime = now.subtract(const Duration(days: 7));
        break;
      case TimeFrame.thirtyDays:
        startTime = now.subtract(const Duration(days: 30));
        break;
    }

    final data = await DatabaseHelper.instance.getReadingsInTimeRange(startTime, now);
    state = state.copyWith(
      readings: data.reversed.toList(), // descending order
      isLoading: false,
    );
  }

  void setTimeFrame(TimeFrame tf) {
    if (state.selectedTimeFrame == tf) return;
    state = state.copyWith(selectedTimeFrame: tf);
    loadReadings();
  }
}

final glucoseProvider = StateNotifierProvider<GlucoseNotifier, GlucoseState>((ref) {
  return GlucoseNotifier(ref);
});
