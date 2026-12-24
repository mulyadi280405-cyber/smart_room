import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/incident_report.dart';
import '../models/smart_device.dart';
import '../models/weather_data.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  Future<Database>? _opening;

  Future<Database> get database => _opening ??= _open();

  Future<Database> _open() async {
    final basePath = await getDatabasesPath();
    final path = join(basePath, 'smart_room.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE devices_cache (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            location TEXT NOT NULL,
            temperature REAL NOT NULL,
            is_cooler_on INTEGER NOT NULL,
            updated_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE weather_cache (
            id INTEGER PRIMARY KEY,
            city TEXT NOT NULL,
            temperature REAL NOT NULL,
            humidity INTEGER NOT NULL,
            wind_speed REAL NOT NULL,
            fetched_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE pending_reports (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            body TEXT NOT NULL,
            created_at TEXT NOT NULL,
            synced INTEGER NOT NULL DEFAULT 0
          )
        ''');
      },
    );
  }

  // --- CRUD devices_cache ---

  Future<void> insertDevice(SmartDevice device) async {
    final db = await database;
    await db.insert(
      'devices_cache',
      device.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> replaceCachedDevices(List<SmartDevice> devices) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('devices_cache');
      final batch = txn.batch();
      for (final device in devices) {
        batch.insert('devices_cache', device.toMap());
      }
      await batch.commit(noResult: true);
    });
  }

  Future<List<SmartDevice>> getCachedDevices() async {
    final db = await database;
    final rows = await db.query('devices_cache', orderBy: 'rowid ASC');
    return rows.map(SmartDevice.fromMap).toList();
  }

  Future<void> updateDevice(SmartDevice device) async {
    final db = await database;
    await db.update(
      'devices_cache',
      device.toMap(),
      where: 'id = ?',
      whereArgs: [device.id],
    );
  }

  Future<int> deleteDevice(String id) async {
    final db = await database;
    return db.delete(
      'devices_cache',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> countCachedDevices() async {
    final db = await database;
    final rows = await db.rawQuery('SELECT COUNT(*) FROM devices_cache');
    return Sqflite.firstIntValue(rows) ?? 0;
  }

  // --- CRUD weather_cache ---

  Future<void> saveWeatherCache(WeatherData weather) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('weather_cache');
      await txn.insert('weather_cache', weather.toMap());
    });
  }

  Future<WeatherData?> getCachedWeather() async {
    final db = await database;
    final rows = await db.query(
      'weather_cache',
      where: 'id = ?',
      whereArgs: [1],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return WeatherData.fromMap(rows.first);
  }

  Future<int> clearWeatherCache() async {
    final db = await database;
    return db.delete('weather_cache');
  }

  // --- CRUD pending_reports ---

  Future<int> insertReport(IncidentReport report) async {
    final db = await database;
    final map = report.toMap()..remove('id');
    return db.insert('pending_reports', map);
  }

  Future<List<IncidentReport>> getPendingReports() async {
    final db = await database;
    final rows = await db.query(
      'pending_reports',
      where: 'synced = ?',
      whereArgs: [0],
      orderBy: 'id ASC',
    );
    return rows.map(IncidentReport.fromMap).toList();
  }

  Future<int> markReportSynced(int id) async {
    final db = await database;
    return db.update(
      'pending_reports',
      {'synced': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> countPendingReports() async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT COUNT(*) FROM pending_reports WHERE synced = 0',
    );
    return Sqflite.firstIntValue(rows) ?? 0;
  }
}
