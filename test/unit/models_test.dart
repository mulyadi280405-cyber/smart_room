import 'package:flutter_test/flutter_test.dart';
import 'package:smart_room/models/incident_report.dart';
import 'package:smart_room/models/smart_device.dart';
import 'package:smart_room/models/weather_data.dart';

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

  group('IncidentReport', () {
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
  });
}
