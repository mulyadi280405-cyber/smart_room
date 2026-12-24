import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/room_log.dart';
import '../models/smart_device.dart';
import '../services/firestore_service.dart';
import '../storage/database_helper.dart';
import '../storage/settings_storage.dart';

class AutomationState extends ChangeNotifier {
  AutomationState({
    SettingsStorage? storage,
    DatabaseHelper? db,
    FirestoreService? firestore,
  })  : _storage = storage ?? SettingsStorage(),
        _db = db ?? DatabaseHelper.instance,
        _firestore = firestore;

  final SettingsStorage _storage;
  final DatabaseHelper _db;
  final FirestoreService? _firestore;

  final List<SmartDevice> _devices = [];
  final List<RoomLog> _logs = [];
  double _setPoint = 26.0;
  bool _automationEnabled = true;

  String? _activeUid;
  bool _cloudSynced = false;
  bool _seededCloud = false;
  StreamSubscription<List<SmartDevice>>? _devicesSub;
  StreamSubscription<List<RoomLog>>? _logsSub;

  List<SmartDevice> get devices => List.unmodifiable(_devices);
  List<RoomLog> get logs => List.unmodifiable(_logs);
  double get setPoint => _setPoint;
  bool get automationEnabled => _automationEnabled;
  String? get activeUid => _activeUid;
  bool get isCloudSynced => _cloudSynced;

  double get averageRoomTemperature {
    if (_devices.isEmpty) return 0.0;
    final total = _devices.fold<double>(0.0, (sum, d) => sum + d.temperature);
    return total / _devices.length;
  }

  Future<void> load() async {
    _setPoint = await _storage.getDefaultSetPoint();
    _automationEnabled = await _storage.getAutomationEnabled();

    var cached = await _db.getCachedDevices();
    if (cached.isEmpty) {
      final seedDevices = [
        SmartDevice(
          id: 'dev-1',
          name: 'Sensor Lab RPL',
          location: 'Gedung A - Lt. 2',
          temperature: 25.5,
          isCoolerOn: false,
          updatedAt: DateTime.now(),
        ),
        SmartDevice(
          id: 'dev-2',
          name: 'Sensor Ruang Server',
          location: 'Gedung B - Lt. 1',
          temperature: 29.0,
          isCoolerOn: true,
          updatedAt: DateTime.now(),
        ),
      ];
      await _db.replaceCachedDevices(seedDevices);
      cached = await _db.getCachedDevices();
    }

    _devices
      ..clear()
      ..addAll(cached);
  }

  void attachUser(String uid) {
    if (_activeUid == uid && _devicesSub != null) return;
    detachUser(notify: false);
    _activeUid = uid;
    _seededCloud = false;

    final cloud = _firestore;
    if (cloud == null) return;

    _devicesSub = cloud.watchDevices(uid).listen(
      (remoteDevices) {
        _cloudSynced = true;
        if (remoteDevices.isEmpty && !_seededCloud && _devices.isNotEmpty) {
          _seededCloud = true;
          for (final device in _devices) {
            cloud.upsertDevice(uid, device).catchError(
                  (Object e) => debugPrint('Gagal seed perangkat ke cloud: $e'),
                );
          }
          notifyListeners();
          return;
        }

        _devices
          ..clear()
          ..addAll(remoteDevices);
        _db.replaceCachedDevices(remoteDevices).catchError(
              (Object e) => debugPrint('Gagal update cache SQLite: $e'),
            );
        notifyListeners();
      },
      onError: (Object e) {
        debugPrint('Stream perangkat Firestore error: $e');
        _cloudSynced = false;
        notifyListeners();
      },
    );

    _logsSub = cloud.watchLogs(uid).listen(
      (remoteLogs) {
        _logs
          ..clear()
          ..addAll(remoteLogs);
        notifyListeners();
      },
      onError: (Object e) {
        debugPrint('Stream log Firestore error: $e');
      },
    );
  }

  void detachUser({bool notify = true}) {
    _devicesSub?.cancel();
    _logsSub?.cancel();
    _devicesSub = null;
    _logsSub = null;
    _activeUid = null;
    _cloudSynced = false;
    _seededCloud = false;
    if (notify) notifyListeners();
  }

  Future<void> addDevice({
    required String name,
    required String location,
    double initialTemp = 25.0,
  }) async {
    final device = SmartDevice(
      id: 'dev-${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      location: location,
      temperature: initialTemp,
      isCoolerOn: _automationEnabled && initialTemp > _setPoint,
      updatedAt: DateTime.now(),
    );
    await _db.insertDevice(device);
    _devices.add(device);
    _syncDeviceToCloud(device);
    _addLog(
      deviceName: device.name,
      temperature: device.temperature,
      message: 'Perangkat baru ditambahkan di ${device.location}.',
      isAlert: false,
    );
    notifyListeners();
  }

  Future<void> deleteDevice(String id) async {
    final index = _devices.indexWhere((d) => d.id == id);
    if (index == -1) return;
    final removed = _devices[index];
    await _db.deleteDevice(id);
    _devices.removeAt(index);

    final uid = _activeUid;
    final cloud = _firestore;
    if (uid != null && cloud != null) {
      cloud.deleteDevice(uid, id).catchError(
            (Object e) => debugPrint('Gagal hapus perangkat di Firestore: $e'),
          );
    }

    _addLog(
      deviceName: removed.name,
      temperature: removed.temperature,
      message: 'Perangkat dihapus dari daftar monitoring.',
      isAlert: false,
    );
    notifyListeners();
  }

  void setAutomationEnabled(bool value) {
    if (_automationEnabled == value) return;
    _automationEnabled = value;
    _storage.setAutomationEnabled(value);
    _syncSettingsToCloud();
    _applyAutomationRules();
    notifyListeners();
  }

  void setSetPoint(double value) {
    if (_setPoint == value) return;
    _setPoint = value;
    _storage.setDefaultSetPoint(value);
    _syncSettingsToCloud();
    _applyAutomationRules();
    notifyListeners();
  }

  Future<void> resetPreferences() async {
    await _storage.resetAutomationPrefs();
    _setPoint = 26.0;
    _automationEnabled = true;
    _syncSettingsToCloud();
    _applyAutomationRules();
    notifyListeners();
  }

  void updateDeviceTemperature(String id, double newTemp) {
    final index = _devices.indexWhere((d) => d.id == id);
    if (index == -1) return;

    final current = _devices[index];
    final shouldCool =
        _automationEnabled ? newTemp > _setPoint : current.isCoolerOn;

    final updated = current.copyWith(
      temperature: newTemp,
      isCoolerOn: shouldCool,
      updatedAt: DateTime.now(),
    );
    _devices[index] = updated;
    _db.updateDevice(updated).catchError(
          (Object e) => debugPrint('Gagal menyimpan suhu perangkat: $e'),
        );
    _syncDeviceToCloud(updated);

    if (newTemp > _setPoint) {
      _addLog(
        deviceName: current.name,
        temperature: newTemp,
        message: _automationEnabled
            ? 'Suhu melampaui set point! Pendingin aktif otomatis.'
            : 'Suhu melampaui set point (otomasi nonaktif).',
        isAlert: true,
      );
    }
    notifyListeners();
  }

  void toggleCoolerManual(String id, bool value) {
    final index = _devices.indexWhere((d) => d.id == id);
    if (index == -1) return;
    final current = _devices[index];
    final updated = current.copyWith(
      isCoolerOn: value,
      updatedAt: DateTime.now(),
    );
    _devices[index] = updated;
    _db.updateDevice(updated).catchError(
          (Object e) => debugPrint('Gagal menyimpan status pendingin: $e'),
        );
    _syncDeviceToCloud(updated);

    _addLog(
      deviceName: current.name,
      temperature: current.temperature,
      message: value
          ? 'Pendingin dinyalakan manual.'
          : 'Pendingin dimatikan manual.',
      isAlert: false,
    );
    notifyListeners();
  }

  void recordLog({
    required String deviceName,
    required double temperature,
    required String message,
    bool isAlert = false,
  }) {
    _addLog(
      deviceName: deviceName,
      temperature: temperature,
      message: message,
      isAlert: isAlert,
    );
    notifyListeners();
  }

  void _syncDeviceToCloud(SmartDevice device) {
    final uid = _activeUid;
    final cloud = _firestore;
    if (uid == null || cloud == null) return;
    cloud.upsertDevice(uid, device).catchError(
          (Object e) => debugPrint('Gagal sinkron perangkat ke Firestore: $e'),
        );
  }

  void _syncSettingsToCloud() {
    final uid = _activeUid;
    final cloud = _firestore;
    if (uid == null || cloud == null) return;
    cloud
        .saveAutomationSettings(
          uid: uid,
          setPoint: _setPoint,
          automationEnabled: _automationEnabled,
        )
        .catchError(
          (Object e) => debugPrint('Gagal sinkron setting ke Firestore: $e'),
        );
  }

  void _applyAutomationRules() {
    if (!_automationEnabled) return;
    for (var i = 0; i < _devices.length; i++) {
      final d = _devices[i];
      final needCool = d.temperature > _setPoint;
      if (d.isCoolerOn != needCool) {
        final updated = d.copyWith(
          isCoolerOn: needCool,
          updatedAt: DateTime.now(),
        );
        _devices[i] = updated;
        _db.updateDevice(updated).catchError(
              (Object e) => debugPrint('Gagal update otomasi perangkat: $e'),
            );
        _syncDeviceToCloud(updated);
      }
    }
  }

  void _addLog({
    required String deviceName,
    required double temperature,
    required String message,
    required bool isAlert,
  }) {
    final log = RoomLog(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      deviceName: deviceName,
      temperature: temperature,
      setPoint: _setPoint,
      message: message,
      isAlert: isAlert,
      createdAt: DateTime.now(),
    );
    _logs.insert(0, log);
    if (_logs.length > 50) _logs.removeLast();

    final uid = _activeUid;
    final cloud = _firestore;
    if (uid != null && cloud != null) {
      cloud.addLog(uid, log).catchError(
            (Object e) => debugPrint('Gagal simpan log ke Firestore: $e'),
          );
    }
  }

  @override
  void dispose() {
    detachUser(notify: false);
    super.dispose();
  }
}
