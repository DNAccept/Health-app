import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/glucose_reading.dart';
import '../services/ble/ble_service.dart';
import '../services/ble/mock_ble_service.dart';

class BleState {
  final bool isMockMode;
  final BleConnectionState connectionState;
  final String statusMessage;
  final GlucoseReading? latestReading;

  BleState({
    required this.isMockMode,
    required this.connectionState,
    required this.statusMessage,
    this.latestReading,
  });

  BleState copyWith({
    bool? isMockMode,
    BleConnectionState? connectionState,
    String? statusMessage,
    GlucoseReading? latestReading,
  }) {
    return BleState(
      isMockMode: isMockMode ?? this.isMockMode,
      connectionState: connectionState ?? this.connectionState,
      statusMessage: statusMessage ?? this.statusMessage,
      latestReading: latestReading ?? this.latestReading,
    );
  }
}

class BleNotifier extends StateNotifier<BleState> {
  final BleService _bleService = BleService();
  final MockBleService _mockBleService = MockBleService();
  StreamSubscription? _readingSub;

  BleNotifier()
      : super(BleState(
          isMockMode: true, // Default to mock simulator for immediate functionality
          connectionState: BleConnectionState.connected,
          statusMessage: "Simulated BLE Stream Active",
        )) {
    _initMockMode();
  }

  void _initMockMode() {
    _mockBleService.startSimulation();
    _readingSub = _mockBleService.readingStream.listen((reading) {
      state = state.copyWith(
        latestReading: reading,
        connectionState: BleConnectionState.connected,
        statusMessage: "Receiving Mock ESP32 Data",
      );
    });
  }

  void toggleMockMode(bool enableMock) {
    if (enableMock == state.isMockMode) return;

    _readingSub?.cancel();
    if (enableMock) {
      _bleService.disconnect();
      _mockBleService.startSimulation();
      _readingSub = _mockBleService.readingStream.listen((reading) {
        state = state.copyWith(latestReading: reading);
      });
      state = state.copyWith(
        isMockMode: true,
        connectionState: BleConnectionState.connected,
        statusMessage: "Simulated BLE Stream Active",
      );
    } else {
      _mockBleService.stopSimulation();
      _readingSub = _bleService.readingStream.listen((reading) {
        state = state.copyWith(latestReading: reading);
      });
      state = state.copyWith(
        isMockMode: false,
        connectionState: BleConnectionState.disconnected,
        statusMessage: "Hardware BLE Active (Disconnected)",
      );
    }
  }

  Future<void> startScan() async {
    if (state.isMockMode) return;
    state = state.copyWith(
      connectionState: BleConnectionState.scanning,
      statusMessage: "Scanning for ESP32 Glucose Wristband...",
    );
    await _bleService.startScan();
  }

  MockBleService get mockService => _mockBleService;
  BleService get bleService => _bleService;

  @override
  void dispose() {
    _readingSub?.cancel();
    _mockBleService.dispose();
    _bleService.dispose();
    super.dispose();
  }
}

final bleProvider = StateNotifierProvider<BleNotifier, BleState>((ref) {
  return BleNotifier();
});
