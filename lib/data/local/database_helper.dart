import 'dart:async';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import '../models/glucose_reading.dart';
import '../models/calibration_entry.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('glucose_monitor.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final path = join(docsDir.path, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE readings (
        id TEXT PRIMARY KEY,
        timestamp INTEGER NOT NULL,
        glucoseEstimate REAL NOT NULL,
        confidence REAL NOT NULL,
        heartRate INTEGER NOT NULL,
        skinTemp REAL NOT NULL,
        motionFlag INTEGER NOT NULL,
        trend INTEGER NOT NULL,
        isSynced INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE calibrations (
        id TEXT PRIMARY KEY,
        timestamp INTEGER NOT NULL,
        referenceValue REAL NOT NULL,
        pairedDeviceReading REAL NOT NULL,
        errorDelta REAL NOT NULL,
        isSynced INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_readings_timestamp ON readings(timestamp DESC);
    ''');
  }

  // --- Readings CRUD ---

  Future<int> insertReading(GlucoseReading reading) async {
    final db = await instance.database;
    return await db.insert(
      'readings',
      reading.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<GlucoseReading>> getRecentReadings({int limit = 100}) async {
    final db = await instance.database;
    final maps = await db.query(
      'readings',
      orderBy: 'timestamp DESC',
      limit: limit,
    );
    return maps.map((m) => GlucoseReading.fromMap(m)).toList();
  }

  Future<List<GlucoseReading>> getReadingsInTimeRange(DateTime start, DateTime end) async {
    final db = await instance.database;
    final maps = await db.query(
      'readings',
      where: 'timestamp >= ? AND timestamp <= ?',
      whereArgs: [start.millisecondsSinceEpoch, end.millisecondsSinceEpoch],
      orderBy: 'timestamp ASC',
    );
    return maps.map((m) => GlucoseReading.fromMap(m)).toList();
  }

  Future<List<GlucoseReading>> getUnsyncedReadings() async {
    final db = await instance.database;
    final maps = await db.query(
      'readings',
      where: 'isSynced = 0',
      limit: 50,
    );
    return maps.map((m) => GlucoseReading.fromMap(m)).toList();
  }

  Future<int> markReadingsSynced(List<String> ids) async {
    if (ids.isEmpty) return 0;
    final db = await instance.database;
    final idList = ids.map((id) => "'$id'").join(',');
    return await db.rawUpdate('UPDATE readings SET isSynced = 1 WHERE id IN ($idList)');
  }

  // --- Calibrations CRUD ---

  Future<int> insertCalibration(CalibrationEntry entry) async {
    final db = await instance.database;
    return await db.insert(
      'calibrations',
      entry.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<CalibrationEntry>> getAllCalibrations() async {
    final db = await instance.database;
    final maps = await db.query(
      'calibrations',
      orderBy: 'timestamp DESC',
    );
    return maps.map((m) => CalibrationEntry.fromMap(m)).toList();
  }
}
