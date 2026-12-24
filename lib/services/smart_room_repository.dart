import '../models/incident_report.dart';
import '../models/weather_data.dart';
import '../storage/database_helper.dart';
import 'weather_api_service.dart';

class WeatherResult {
  final WeatherData weather;
  final bool fromCache;

  const WeatherResult({required this.weather, required this.fromCache});
}

class SmartRoomRepository {
  SmartRoomRepository({WeatherApiService? api, DatabaseHelper? db})
      : _api = api ?? WeatherApiService(),
        _db = db ?? DatabaseHelper.instance;

  final WeatherApiService _api;
  final DatabaseHelper _db;

  /// Pola offline-first: coba ambil dari Open-Meteo lalu simpan ke SQLite.
  /// Jika gagal dan cache tersedia, kembalikan cache dengan fromCache = true.
  Future<WeatherResult> loadOutdoorWeather() async {
    try {
      final weather = await _api.fetchOutdoorWeather();
      await _db.saveWeatherCache(weather);
      return WeatherResult(weather: weather, fromCache: false);
    } catch (e) {
      final cached = await _db.getCachedWeather();
      if (cached == null) rethrow;
      return WeatherResult(weather: cached, fromCache: true);
    }
  }

  /// Kirim laporan insiden suhu (POST). Jika offline/gagal, simpan sebagai
  /// draf lokal pada SQLite dan kembalikan null.
  Future<IncidentReport?> submitOrSaveReport(String title, String body) async {
    final draft = IncidentReport(
      title: title,
      body: body,
      createdAt: DateTime.now().toIso8601String(),
    );
    try {
      return await _api.submitIncidentReport(draft);
    } catch (e) {
      await _db.insertReport(draft);
      return null;
    }
  }

  Future<int> pendingReportCount() => _db.countPendingReports();

  Future<List<IncidentReport>> getPendingReports() => _db.getPendingReports();

  /// Sinkronisasi semua draf laporan yang masih pending satu per satu.
  Future<int> syncPendingReports() async {
    final pending = await _db.getPendingReports();
    var count = 0;
    for (final report in pending) {
      await _api.submitIncidentReport(report);
      await _db.markReportSynced(report.id!);
      count++;
    }
    return count;
  }
}
