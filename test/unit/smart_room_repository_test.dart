import 'package:flutter_test/flutter_test.dart';
import 'package:smart_room/services/smart_room_repository.dart';
import '../helpers/fakes.dart';

void main() {
  late FakeWeatherApiService api;
  late FakeDatabaseHelper db;
  late SmartRoomRepository repo;

  setUp(() {
    api = FakeWeatherApiService();
    db = FakeDatabaseHelper();
    repo = SmartRoomRepository(api: api, db: db);
  });

  group('loadOutdoorWeather', () {
    test('online: mengembalikan data API dan menyimpan cache', () async {
      final result = await repo.loadOutdoorWeather();
      expect(result.fromCache, isFalse);
      expect(result.weather.temperature, 30.5);
      expect(db.cachedWeather, isNotNull);
    });

    test('offline dengan cache: mengembalikan data cache', () async {
      db.cachedWeather = api.weather;
      api.fail = true;
      final result = await repo.loadOutdoorWeather();
      expect(result.fromCache, isTrue);
      expect(result.weather.temperature, 30.5);
    });

    test('offline tanpa cache: melempar exception', () async {
      api.fail = true;
      await expectLater(repo.loadOutdoorWeather(), throwsException);
    });
  });

  group('submitOrSaveReport & syncPendingReports', () {
    test('online: laporan langsung terkirim tanpa membuat draf', () async {
      final created = await repo.submitOrSaveReport('Judul', 'Isi laporan');
      expect(created?.id, 101);
      expect(await repo.pendingReportCount(), 0);
    });

    test('offline: laporan disimpan sebagai draf lalu disinkronkan saat online',
        () async {
      api.fail = true;
      final created = await repo.submitOrSaveReport('Judul', 'Isi laporan');
      expect(created, isNull);
      expect(await repo.pendingReportCount(), 1);

      api.fail = false;
      final syncedCount = await repo.syncPendingReports();
      expect(syncedCount, 1);
      expect(await repo.pendingReportCount(), 0);
    });
  });
}
