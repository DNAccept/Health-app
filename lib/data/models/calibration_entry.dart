class CalibrationEntry {
  final String id;
  final DateTime timestamp;
  final double referenceValue;   // Finger-stick reading in mg/dL
  final double pairedDeviceReading; // Paired wrist device reading in mg/dL
  final double errorDelta;        // Difference (reference - paired)
  final bool isSynced;

  CalibrationEntry({
    required this.id,
    required this.timestamp,
    required this.referenceValue,
    required this.pairedDeviceReading,
    required this.errorDelta,
    this.isSynced = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'referenceValue': referenceValue,
      'pairedDeviceReading': pairedDeviceReading,
      'errorDelta': errorDelta,
      'isSynced': isSynced ? 1 : 0,
    };
  }

  factory CalibrationEntry.fromMap(Map<String, dynamic> map) {
    return CalibrationEntry(
      id: map['id'],
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp']),
      referenceValue: (map['referenceValue'] as num).toDouble(),
      pairedDeviceReading: (map['pairedDeviceReading'] as num).toDouble(),
      errorDelta: (map['errorDelta'] as num).toDouble(),
      isSynced: map['isSynced'] == 1,
    );
  }
}
