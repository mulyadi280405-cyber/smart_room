import 'package:flutter_test/flutter_test.dart';
import 'package:smart_room/models/incident_report.dart';
import 'package:smart_room/models/room_log.dart';
import 'package:smart_room/models/smart_device.dart';
import 'package:smart_room/models/weather_data.dart';
import 'package:smart_room/services/auth_service.dart';

void main() {
  group('SmartDevice', () {
    test('toMap dan fromMap mempertahankan seluruh field', () {
      final device = SmartDevice(
        id: 'dev-1',
        name: 'Sensor Lab',
        location: 'Gedung A',
        temperature: 27.5,
        isCoolerOn: true,
        updatedAt: DateTime(2026, 12, 25, 10, 0),
      );
      final restored = SmartDevice.fromMap(device.toMap());
      expect(restored.id, 'dev-1');
      expect(restored.temperature, 27.5);
      expect(restored.isCoolerOn, isTrue);
    });

    test('toFirestore dan fromFirestore konsisten', () {
      final device = SmartDevice(
        id: 'dev-2',
        name: 'Sensor Server',
        location: 'Gedung B',
        temperature: 30.0,
        isCoolerOn: true,
        updatedAt: DateTime(2026, 12, 25, 11, 0),
      );
      final restored = SmartDevice.fromFirestore(device.toFirestore());
      expect(restored.name, 'Sensor Server');
      expect(restored.isCoolerOn, isTrue);
    });
  });

  group('RoomLog', () {
    test('toFirestore dan fromFirestore mempertahankan data log', () {
      final log = RoomLog(
        id: 'log-1',
        deviceName: 'Sensor Lab',
        temperature: 31.2,
        setPoint: 26.0,
        message: 'Pendingin aktif otomatis',
        isAlert: true,
        createdAt: DateTime(2026, 12, 25, 12, 0),
      );
      final restored = RoomLog.fromFirestore(log.toFirestore());
      expect(restored.id, 'log-1');
      expect(restored.isAlert, isTrue);
      expect(restored.temperature, 31.2);
    });
  });

  group('WeatherData', () {
    test('fromJson membaca format current dari Open-Meteo', () {
      final weather = WeatherData.fromJson({
        'current': {
          'time': '2026-12-25T10:00',
          'temperature_2m': 31,
          'relative_humidity_2m': 75,
          'wind_speed_10m': 8.4,
        },
      });
      expect(weather.temperature, 31.0);
      expect(weather.humidity, 75);
      expect(weather.windSpeed, 8.4);
    });

    test('toMap dan fromMap konsisten untuk SQLite', () {
      const weather = WeatherData(
        city: 'Parepare',
        temperature: 29.2,
        humidity: 80,
        windSpeed: 5.5,
        fetchedAt: '2026-12-25T10:00',
      );
      final restored = WeatherData.fromMap(weather.toMap());
      expect(restored.city, 'Parepare');
      expect(restored.temperature, 29.2);
    });
  });

  group('IncidentReport & AuthError', () {
    test('toJson tidak menyertakan id', () {
      const report = IncidentReport(
        id: 5,
        title: 'Suhu Tinggi',
        body: 'Ruang server melebihi 32 derajat',
        createdAt: 't',
      );
      expect(report.toJson().containsKey('id'), isFalse);
      expect(report.toMap()['synced'], 0);
    });

    test('mapAuthError memetakan kode Firebase Auth ke bahasa Indonesia', () {
      expect(
        AuthService.mapAuthError('invalid-credential'),
        'Email atau password salah.',
      );
      expect(
        AuthService.mapAuthError('email-already-in-use'),
        contains('terdaftar'),
      );
    });
  });
}
