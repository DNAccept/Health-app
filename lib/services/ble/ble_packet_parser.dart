import 'dart:typed_data';
import 'package:uuid/uuid.dart';
import '../../core/utils/glucose_formatter.dart';
import '../../data/models/glucose_reading.dart';

class BlePacketParser {
  /// Decodes raw Bluetooth GATT characteristic bytes from ESP32-C3
  /// Payload format (12 bytes):
  /// [0..3]: uint32 timestamp seconds
  /// [4..5]: uint16 glucose estimate (mg/dL * 10)
  /// [6]: uint8 confidence (0-100%)
  /// [7]: uint8 heart rate (BPM)
  /// [8..9]: int16 skin temp (Celsius * 100)
  /// [10]: uint8 motion flag (0 or 1)
  /// [11]: uint8 trend direction (0=risingFast, 1=rising, 2=stable, 3=falling, 4=fallingFast)
  static GlucoseReading? parseGlucosePayload(List<int> bytes) {
    if (bytes.length < 12) return null;

    final data = ByteData.sublistView(Uint8List.fromList(bytes));

    final tsSec = data.getUint32(0, Endian.little);
    final timestamp = tsSec > 0 
        ? DateTime.fromMillisecondsSinceEpoch(tsSec * 1000)
        : DateTime.now();

    final glucoseVal = data.getUint16(4, Endian.little) / 10.0;
    final confidence = data.getUint8(6) / 100.0;
    final heartRate = data.getUint8(7);
    final skinTemp = data.getInt16(8, Endian.little) / 100.0;
    final motionFlag = data.getUint8(10) == 1;
    final trendIdx = data.getUint8(11).clamp(0, 4);

    return GlucoseReading(
      id: const Uuid().v4(),
      timestamp: timestamp,
      glucoseEstimate: glucoseVal,
      confidence: confidence,
      heartRate: heartRate,
      skinTemp: skinTemp,
      motionFlag: motionFlag,
      trend: TrendDirection.values[trendIdx],
      isSynced: false,
    );
  }
}
