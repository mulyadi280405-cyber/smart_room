import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:smart_room/models/incident_report.dart';
import 'package:smart_room/models/smart_device.dart';
import 'package:smart_room/models/weather_data.dart';
import 'package:smart_room/services/weather_api_service.dart';
import 'package:smart_room/state/automation_state.dart';
import 'package:smart_room/state/theme_state.dart';
import 'package:smart_room/storage/database_helper.dart';
import 'package:smart_room/storage/settings_storage.dart';

class FakeSettingsStorage extends Fake implements SettingsStorage {
  bool dark = false;
  double setPoint = 26.0;
  bool automationEnabled = true;

  @override
  Future<bool> getDarkMode() async => dark;

  @override
  Future<void> setDarkMode(bool value) async {
    dark = value;
  }

  @override
  Future<double> getDefaultSetPoint() async => setPoint;

  @override
  Future<void> setDefaultSetPoint(double value) async {
    setPoint = value;
  }

  @override
  Future<bool> getAutomationEnabled() async => automationEnabled;

  @override
  Future<void> setAutomationEnabled(bool value) async {
    automationEnabled = value;
  }

  @override
  Future<void> resetAutomationPrefs() async {
    setPoint = 26.0;
    automationEnabled = true;
  }
}

class FakeWeatherApiService extends Fake implements WeatherApiService {
  WeatherData weather = const WeatherData(
    city: 'Parepare (Kampus ITH)',
    temperature: 30.5,
    humidity: 78,
    windSpeed: 10.2,
    fetchedAt: '2026-12-25T10:00',
  );
  bool fail = false;
  final List<IncidentReport> submitted = [];

  @override
  Future<WeatherData> fetchOutdoorWeather({
    double latitude = -4.0135,
    double longitude = 119.6255,
    String city = 'Parepare (Kampus ITH)',
  }) async {
    if (fail) throw Exception('offline');
    return weather;
  }

  @override
  Future<IncidentReport> submitIncidentReport(IncidentReport report) async {
    if (fail) throw Exception('offline');
    submitted.add(report);
    return IncidentReport(
      id: 101,
      title: report.title,
      body: report.body,
      createdAt: report.createdAt,
      synced: true,
    );
  }
}

class FakeDatabaseHelper extends Fake implements DatabaseHelper {
  List<SmartDevice> devices = [];
  WeatherData? cachedWeather;
  final List<IncidentReport> reports = [];
  int _nextReportId = 1;

  @override
  Future<void> insertDevice(SmartDevice device) async {
    devices.removeWhere((d) => d.id == device.id);
    devices.add(device);
  }

  @override
  Future<void> replaceCachedDevices(List<SmartDevice> items) async {
    devices = List.of(items);
  }

  @override
  Future<List<SmartDevice>> getCachedDevices() async => List.of(devices);

  @override
  Future<void> updateDevice(SmartDevice device) async {
    final i = devices.indexWhere((d) => d.id == device.id);
    if (i != -1) devices[i] = device;
  }

  @override
  Future<int> deleteDevice(String id) async {
    devices.removeWhere((d) => d.id == id);
    return 1;
  }

  @override
  Future<int> countCachedDevices() async => devices.length;

  @override
  Future<void> saveWeatherCache(WeatherData weather) async {
    cachedWeather = weather;
  }

  @override
  Future<WeatherData?> getCachedWeather() async => cachedWeather;

  @override
  Future<int> clearWeatherCache() async {
    cachedWeather = null;
    return 1;
  }

  @override
  Future<int> insertReport(IncidentReport report) async {
    final id = _nextReportId++;
    reports.add(
      IncidentReport(
        id: id,
        title: report.title,
        body: report.body,
        createdAt: report.createdAt,
        synced: false,
      ),
    );
    return id;
  }

  @override
  Future<List<IncidentReport>> getPendingReports() async =>
      reports.where((r) => !r.synced).toList();

  @override
  Future<int> markReportSynced(int id) async {
    final i = reports.indexWhere((r) => r.id == id);
    if (i != -1) {
      final old = reports[i];
      reports[i] = IncidentReport(
        id: id,
        title: old.title,
        body: old.body,
        createdAt: old.createdAt,
        synced: true,
      );
    }
    return 1;
  }

  @override
  Future<int> countPendingReports() async =>
      reports.where((r) => !r.synced).length;
}

Widget buildTestApp({
  required Widget home,
  ThemeState? theme,
  AutomationState? automation,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider.value(
        value: theme ?? ThemeState(FakeSettingsStorage()),
      ),
      ChangeNotifierProvider.value(
        value: automation ??
            AutomationState(
              storage: FakeSettingsStorage(),
              db: FakeDatabaseHelper(),
            ),
      ),
    ],
    child: MaterialApp(home: home),
  );
}
