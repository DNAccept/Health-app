import 'dart:async';
import 'dart:math';
import 'package:uuid/uuid.dart';
import '../../core/utils/glucose_formatter.dart';
import '../../data/models/glucose_reading.dart';
import '../../data/local/database_helper.dart';

class MockBleService {
  StreamController<GlucoseReading>? _readingController;
  Timer? _timer;
  bool _isRunning = false;

  double _currentGlucose = 118.0;
  double _phase = 0.0;
  final Random _random = Random();

  Stream<GlucoseReading> get readingStream {
    _readingController ??= StreamController<GlucoseReading>.broadcast();
    return _readingController!.stream;
  }

  bool get isRunning => _isRunning;

  void startSimulation() {
    if (_isRunning) return;
    _isRunning = true;
    _readingController ??= StreamController<GlucoseReading>.broadcast();

    // Emit reading every 5 seconds for responsive live demo
    _timer = Timer.periodic(const Duration(seconds: 5), (_) async {
      _generateNextReading();
    });

    // Also seed database with historical 24h readings if database is empty
    _seedHistoricalDataIfNeeded();
  }

  void stopSimulation() {
    _timer?.cancel();
    _isRunning = false;
  }

  Future<void> _seedHistoricalDataIfNeeded() async {
    final existing = await DatabaseHelper.instance.getRecentReadings(limit: 10);
    if (existing.isNotEmpty) return;

    final now = DateTime.now();
    final List<GlucoseReading> seedList = [];
    double simVal = 105.0;

    // Generate 48 historical points over the last 24 hours (every 30 mins)
    for (int i = 48; i >= 0; i--) {
      final time = now.subtract(Duration(minutes: i * 30));
      // Simulate meal spike around 12h ago and 4h ago
      final hourOfDay = time.hour;
      double mealOffset = 0.0;
      if (hourOfDay >= 8 && hourOfDay <= 10) {
        mealOffset = 45.0 * sin((hourOfDay - 8) / 2.0 * pi);
      } else if (hourOfDay >= 13 && hourOfDay <= 15) {
        mealOffset = 55.0 * sin((hourOfDay - 13) / 2.0 * pi);
      } else if (hourOfDay >= 19 && hourOfDay <= 21) {
        mealOffset = 60.0 * sin((hourOfDay - 19) / 2.0 * pi);
      }

      final baseNoise = (_random.nextDouble() - 0.5) * 4.0;
      simVal = (100.0 + mealOffset + baseNoise).clamp(65.0, 240.0);

      final reading = GlucoseReading(
        id: const Uuid().v4(),
        timestamp: time,
        glucoseEstimate: simVal,
        confidence: 0.92 + (_random.nextDouble() * 0.07),
        heartRate: 68 + _random.nextInt(15),
        skinTemp: 33.5 + (_random.nextDouble() * 1.2),
        motionFlag: _random.nextDouble() > 0.95,
        trend: simVal > 150 ? TrendDirection.rising : TrendDirection.stable,
        isSynced: false,
      );

      seedList.add(reading);
      await DatabaseHelper.instance.insertReading(reading);
    }
  }

  void _generateNextReading() async {
    _phase += 0.15;
    // Sinusoidal drift + random walk
    final delta = (sin(_phase) * 1.8) + ((_random.nextDouble() - 0.48) * 2.5);
    _currentGlucose = (_currentGlucose + delta).clamp(60.0, 260.0);

    TrendDirection trend;
    if (delta > 2.0) {
      trend = TrendDirection.risingFast;
    } else if (delta > 0.5) {
      trend = TrendDirection.rising;
    } else if (delta < -2.0) {
      trend = TrendDirection.fallingFast;
    } else if (delta < -0.5) {
      trend = TrendDirection.falling;
    } else {
      trend = TrendDirection.stable;
    }

    final reading = GlucoseReading(
      id: const Uuid().v4(),
      timestamp: DateTime.now(),
      glucoseEstimate: double.parse(_currentGlucose.toStringAsFixed(1)),
      confidence: 0.90 + (_random.nextDouble() * 0.09),
      heartRate: 72 + _random.nextInt(10),
      skinTemp: double.parse((34.0 + (_random.nextDouble() * 0.8)).toStringAsFixed(1)),
      motionFlag: _random.nextDouble() > 0.92,
      trend: trend,
      isSynced: false,
    );

    // Save to local SQLite
    await DatabaseHelper.instance.insertReading(reading);

    if (_readingController != null && !_readingController!.isClosed) {
      _readingController!.add(reading);
    }
  }

  void dispose() {
    stopSimulation();
    _readingController?.close();
  }
}
