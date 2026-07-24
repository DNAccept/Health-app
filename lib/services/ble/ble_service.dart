import 'dart:async';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../../core/constants/ble_constants.dart';
import '../../data/models/glucose_reading.dart';
import '../../data/local/database_helper.dart';
import 'ble_packet_parser.dart';

enum BleConnectionState { disconnected, scanning, connecting, connected }

class BleService {
  BluetoothDevice? _connectedDevice;
  BluetoothCharacteristic? _glucoseCharacteristic;
  StreamSubscription? _adapterSubscription;
  StreamSubscription? _notifySubscription;

  BleConnectionState _connectionState = BleConnectionState.disconnected;
  final StreamController<BleConnectionState> _stateController = StreamController<BleConnectionState>.broadcast();
  final StreamController<GlucoseReading> _readingController = StreamController<GlucoseReading>.broadcast();

  BleConnectionState get connectionState => _connectionState;
  Stream<BleConnectionState> get stateStream => _stateController.stream;
  Stream<GlucoseReading> get readingStream => _readingController.stream;
  BluetoothDevice? get connectedDevice => _connectedDevice;

  void _updateState(BleConnectionState newState) {
    _connectionState = newState;
    _stateController.add(newState);
  }

  Future<bool> isBluetoothSupported() async {
    return await FlutterBluePlus.isSupported;
  }

  Future<void> startScan({Function(List<ScanResult>)? onResults}) async {
    _updateState(BleConnectionState.scanning);

    // Wait for bluetooth adapter to be powered on
    if (await FlutterBluePlus.adapterState.first != BluetoothAdapterState.on) {
      await FlutterBluePlus.turnOn();
    }

    await FlutterBluePlus.startScan(
      withServices: [Guid(BleConstants.glucoseServiceUuid)],
      timeout: const Duration(seconds: 15),
    );

    FlutterBluePlus.scanResults.listen((results) {
      if (onResults != null) onResults(results);
    });
  }

  Future<void> stopScan() async {
    await FlutterBluePlus.stopScan();
    if (_connectionState == BleConnectionState.scanning) {
      _updateState(BleConnectionState.disconnected);
    }
  }

  Future<bool> connectToDevice(BluetoothDevice device) async {
    _updateState(BleConnectionState.connecting);
    try {
      await device.connect(autoConnect: true, timeout: const Duration(seconds: 10));
      _connectedDevice = device;
      _updateState(BleConnectionState.connected);

      await _discoverServices(device);
      return true;
    } catch (e) {
      _updateState(BleConnectionState.disconnected);
      return false;
    }
  }

  Future<void> _discoverServices(BluetoothDevice device) async {
    final services = await device.discoverServices();
    for (final service in services) {
      if (service.uuid.toString().toLowerCase() == BleConstants.glucoseServiceUuid.toLowerCase()) {
        for (final char in service.characteristics) {
          if (char.uuid.toString().toLowerCase() == BleConstants.glucoseEstimateCharUuid.toLowerCase()) {
            _glucoseCharacteristic = char;
            await _subscribeToGlucose(char);
          }
        }
      }
    }
  }

  Future<void> _subscribeToGlucose(BluetoothCharacteristic char) async {
    await char.setNotifyValue(true);
    _notifySubscription = char.lastValueStream.listen((bytes) async {
      if (bytes.isNotEmpty) {
        final reading = BlePacketParser.parseGlucosePayload(bytes);
        if (reading != null) {
          await DatabaseHelper.instance.insertReading(reading);
          _readingController.add(reading);
        }
      }
    });
  }

  Future<void> disconnect() async {
    await _notifySubscription?.cancel();
    await _connectedDevice?.disconnect();
    _connectedDevice = null;
    _glucoseCharacteristic = null;
    _updateState(BleConnectionState.disconnected);
  }

  void dispose() {
    _stateController.close();
    _readingController.close();
    _notifySubscription?.cancel();
    _adapterSubscription?.cancel();
  }
}
