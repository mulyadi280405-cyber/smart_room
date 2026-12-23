import 'package:flutter/foundation.dart';
import '../models/room_log.dart';
import '../models/smart_device.dart';

class AutomationState extends ChangeNotifier {
  AutomationState() {
    _devices.addAll([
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
    ]);
  }

  final List<SmartDevice> _devices = [];
  final List<RoomLog> _logs = [];
  double _setPoint = 26.0;
  bool _automationEnabled = true;

  List<SmartDevice> get devices => List.unmodifiable(_devices);
  List<RoomLog> get logs => List.unmodifiable(_logs);
  double get setPoint => _setPoint;
  bool get automationEnabled => _automationEnabled;

  void setAutomationEnabled(bool value) {
    if (_automationEnabled == value) return;
    _automationEnabled = value;
    _applyAutomationRules();
    notifyListeners();
  }

  void setSetPoint(double value) {
    if (_setPoint == value) return;
    _setPoint = value;
    _applyAutomationRules();
    notifyListeners();
  }

  void updateDeviceTemperature(String id, double newTemp) {
    final index = _devices.indexWhere((d) => d.id == id);
    if (index == -1) return;

    final current = _devices[index];
    final shouldCool =
        _automationEnabled ? newTemp > _setPoint : current.isCoolerOn;

    _devices[index] = current.copyWith(
      temperature: newTemp,
      isCoolerOn: shouldCool,
      updatedAt: DateTime.now(),
    );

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
    _devices[index] = current.copyWith(
      isCoolerOn: value,
      updatedAt: DateTime.now(),
    );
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

  void _applyAutomationRules() {
    if (!_automationEnabled) return;
    for (var i = 0; i < _devices.length; i++) {
      final d = _devices[i];
      final needCool = d.temperature > _setPoint;
      if (d.isCoolerOn != needCool) {
        _devices[i] = d.copyWith(
          isCoolerOn: needCool,
          updatedAt: DateTime.now(),
        );
      }
    }
  }

  void _addLog({
    required String deviceName,
    required double temperature,
    required String message,
    required bool isAlert,
  }) {
    _logs.insert(
      0,
      RoomLog(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        deviceName: deviceName,
        temperature: temperature,
        setPoint: _setPoint,
        message: message,
        isAlert: isAlert,
        createdAt: DateTime.now(),
      ),
    );
    if (_logs.length > 50) _logs.removeLast();
  }
}
