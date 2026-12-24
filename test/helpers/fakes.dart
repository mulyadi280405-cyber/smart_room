import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:smart_room/models/auth_user.dart';
import 'package:smart_room/models/incident_report.dart';
import 'package:smart_room/models/room_log.dart';
import 'package:smart_room/models/smart_device.dart';
import 'package:smart_room/models/weather_data.dart';
import 'package:smart_room/services/auth_service.dart';
import 'package:smart_room/services/fcm_service.dart';
import 'package:smart_room/services/firestore_service.dart';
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

class FakeAuthService extends Fake implements AuthService {
  FakeAuthService({AuthUser? initialUser}) : _current = initialUser;

  final _controller = StreamController<AuthUser?>.broadcast();
  AuthUser? _current;
  bool shouldFail = false;

  @override
  AuthUser? get currentUser => _current;

  @override
  Stream<AuthUser?> authStateChanges() async* {
    yield _current;
    yield* _controller.stream;
  }

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    if (shouldFail) throw Exception('Email atau password salah.');
    _current = AuthUser(uid: 'uid-test', email: email, displayName: 'Tester');
    _controller.add(_current);
    return _current!;
  }

  @override
  Future<AuthUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    if (shouldFail) throw Exception('Email sudah terdaftar.');
    _current = AuthUser(uid: 'uid-new', email: email, displayName: name);
    _controller.add(_current);
    return _current!;
  }

  @override
  Future<void> signOut() async {
    _current = null;
    _controller.add(null);
  }

  void dispose() {
    _controller.close();
  }
}

class FakeFirestoreService extends Fake implements FirestoreService {
  final Map<String, SmartDevice> devices = {};
  final List<RoomLog> logs = [];
  String? savedFcmToken;

  final _devicesController = StreamController<List<SmartDevice>>.broadcast();
  final _logsController = StreamController<List<RoomLog>>.broadcast();

  @override
  Future<void> saveUserProfile({
    required String uid,
    required String name,
    required String email,
  }) async {}

  @override
  Future<void> saveFcmToken({
    required String uid,
    required String token,
  }) async {
    savedFcmToken = token;
  }

  @override
  Future<void> saveAutomationSettings({
    required String uid,
    required double setPoint,
    required bool automationEnabled,
  }) async {}

  @override
  Stream<List<SmartDevice>> watchDevices(String uid) async* {
    yield devices.values.toList();
    yield* _devicesController.stream;
  }

  @override
  Future<void> upsertDevice(String uid, SmartDevice device) async {
    devices[device.id] = device;
    _devicesController.add(devices.values.toList());
  }

  @override
  Future<void> deleteDevice(String uid, String deviceId) async {
    devices.remove(deviceId);
    _devicesController.add(devices.values.toList());
  }

  @override
  Stream<List<RoomLog>> watchLogs(String uid) async* {
    yield List.of(logs);
    yield* _logsController.stream;
  }

  @override
  Future<void> addLog(String uid, RoomLog log) async {
    logs.insert(0, log);
    _logsController.add(List.of(logs));
  }

  void dispose() {
    _devicesController.close();
    _logsController.close();
  }
}

class FakeFcmService extends Fake implements FcmService {
  String? token = 'fake-fcm-token-123';

  @override
  String? get lastToken => token;

  @override
  Future<String?> initForUser(
    String uid, {
    required void Function(String title, String body) onForegroundMessage,
  }) async {
    return token;
  }

  @override
  Future<void> stop() async {}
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
  AuthService? auth,
  FirestoreService? firestore,
  FcmService? fcm,
  ThemeState? theme,
  AutomationState? automation,
}) {
  final storage = FakeSettingsStorage();
  final fs = firestore ?? FakeFirestoreService();
  return MultiProvider(
    providers: [
      Provider<AuthService>.value(value: auth ?? FakeAuthService()),
      Provider<FirestoreService>.value(value: fs),
      Provider<FcmService>.value(value: fcm ?? FakeFcmService()),
      ChangeNotifierProvider.value(value: theme ?? ThemeState(storage)),
      ChangeNotifierProvider.value(
        value: automation ??
            AutomationState(
              storage: storage,
              db: FakeDatabaseHelper(),
              firestore: fs,
            ),
      ),
    ],
    child: MaterialApp(home: home),
  );
}
