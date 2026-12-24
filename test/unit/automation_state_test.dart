import 'package:flutter_test/flutter_test.dart';
import 'package:smart_room/state/automation_state.dart';
import '../helpers/fakes.dart';

void main() {
  late FakeSettingsStorage storage;
  late FakeDatabaseHelper db;
  late FakeFirestoreService firestore;
  late AutomationState state;

  setUp(() async {
    storage = FakeSettingsStorage();
    db = FakeDatabaseHelper();
    firestore = FakeFirestoreService();
    state = AutomationState(storage: storage, db: db, firestore: firestore);
    await state.load();
  });

  tearDown(() {
    state.dispose();
    firestore.dispose();
  });

  test('load membuat 2 perangkat awal saat SQLite kosong', () {
    expect(state.devices.length, 2);
    expect(state.setPoint, 26.0);
  });

  test('suhu di atas set point menyalakan pendingin otomatis dan mencatat log',
      () {
    final target = state.devices.first;
    state.updateDeviceTemperature(target.id, 31.0);

    final updated = state.devices.firstWhere((d) => d.id == target.id);
    expect(updated.isCoolerOn, isTrue);
    expect(state.logs.first.isAlert, isTrue);
  });

  test('addDevice dan deleteDevice menyinkronkan ke SQLite dan Firestore',
      () async {
    state.attachUser('uid-1');
    await Future<void>.delayed(Duration.zero);

    await state.addDevice(name: 'Sensor Jaringan', location: 'Gedung C');
    expect(
      state.devices.any((d) => d.name == 'Sensor Jaringan'),
      isTrue,
    );
    expect(
      firestore.devices.values.any((d) => d.name == 'Sensor Jaringan'),
      isTrue,
    );

    final added =
        state.devices.firstWhere((d) => d.name == 'Sensor Jaringan');
    await state.deleteDevice(added.id);
    expect(state.devices.any((d) => d.id == added.id), isFalse);
    expect(firestore.devices.containsKey(added.id), isFalse);
  });
}
