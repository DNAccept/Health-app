import '../../core/utils/glucose_formatter.dart';

class GlucoseReading {
  final String id;
  final DateTime timestamp;
  final double glucoseEstimate; // mg/dL
  final double confidence;      // 0.0 to 1.0 (signal quality)
  final int heartRate;          // BPM
  final double skinTemp;        // Celsius
  final bool motionFlag;        // true if motion artifact detected
  final TrendDirection trend;
  final bool isSynced;

  GlucoseReading({
    required this.id,
    required this.timestamp,
    required this.glucoseEstimate,
    required this.confidence,
    required this.heartRate,
    required this.skinTemp,
    required this.motionFlag,
    required this.trend,
    this.isSynced = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'glucoseEstimate': glucoseEstimate,
      'confidence': confidence,
      'heartRate': heartRate,
      'skinTemp': skinTemp,
      'motionFlag': motionFlag ? 1 : 0,
      'trend': trend.index,
      'isSynced': isSynced ? 1 : 0,
    };
  }

  factory GlucoseReading.fromMap(Map<String, dynamic> map) {
    return GlucoseReading(
      id: map['id'],
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp']),
      glucoseEstimate: (map['glucoseEstimate'] as num).toDouble(),
      confidence: (map['confidence'] as num).toDouble(),
      heartRate: map['heartRate'] as int,
      skinTemp: (map['skinTemp'] as num).toDouble(),
      motionFlag: map['motionFlag'] == 1,
      trend: TrendDirection.values[map['trend'] ?? 2],
      isSynced: map['isSynced'] == 1,
    );
  }

  GlucoseReading copyWith({bool? isSynced}) {
    return GlucoseReading(
      id: id,
      timestamp: timestamp,
      glucoseEstimate: glucoseEstimate,
      confidence: confidence,
      heartRate: heartRate,
      skinTemp: skinTemp,
      motionFlag: motionFlag,
      trend: trend,
      isSynced: isSynced ?? this.isSynced,
    );
  }
}
