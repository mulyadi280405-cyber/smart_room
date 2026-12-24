import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_room/pages/auth_gate.dart';
import 'package:smart_room/pages/create_report_page.dart';
import 'package:smart_room/pages/outdoor_weather_page.dart';
import 'package:smart_room/services/smart_room_repository.dart';
import 'package:smart_room/state/automation_state.dart';
import '../helpers/fakes.dart';

void main() {
  testWidgets('LoginPage memvalidasi input kosong lalu berhasil masuk',
      (tester) async {
    final auth = FakeAuthService();
    final storage = FakeSettingsStorage();
    final db = FakeDatabaseHelper();
    final firestore = FakeFirestoreService();
    final automation =
        AutomationState(storage: storage, db: db, firestore: firestore);
    await automation.load();

    await tester.pumpWidget(
      buildTestApp(
        home: const AuthGate(),
        auth: auth,
        firestore: firestore,
        automation: automation,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Masuk'), findsOneWidget);

    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pump();
    expect(find.text('Masukkan email yang valid'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('login_email')),
      'mulyadi@kampus.ac.id',
    );
    await tester.enterText(
      find.byKey(const Key('login_password')),
      'rahasia123',
    );
    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pumpAndSettle();

    expect(find.text('SmartRoom Dasbor'), findsOneWidget);
    expect(find.text('Sensor Lab RPL'), findsOneWidget);

    auth.dispose();
    firestore.dispose();
  });

  testWidgets('OutdoorWeatherPage menampilkan banner offline dari cache',
      (tester) async {
    final api = FakeWeatherApiService()..fail = true;
    final db = FakeDatabaseHelper()..cachedWeather = api.weather;
    final repo = SmartRoomRepository(api: api, db: db);

    await tester.pumpWidget(
      buildTestApp(home: OutdoorWeatherPage(repository: repo)),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Mode offline: menampilkan data cuaca tersimpan'),
      findsOneWidget,
    );
    expect(find.text('30.5 °C'), findsOneWidget);
  });

  testWidgets('CreateReportPage memvalidasi form sebelum mengirim',
      (tester) async {
    final api = FakeWeatherApiService();
    final db = FakeDatabaseHelper();
    final repo = SmartRoomRepository(api: api, db: db);

    await tester.pumpWidget(
      buildTestApp(home: CreateReportPage(repository: repo)),
    );

    await tester.tap(find.byKey(const Key('report_submit')));
    await tester.pump();
    expect(find.text('Judul minimal 3 karakter'), findsOneWidget);
    expect(find.text('Detail laporan minimal 10 karakter'), findsOneWidget);
  });
}
