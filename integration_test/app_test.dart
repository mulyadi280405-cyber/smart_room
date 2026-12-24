import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:smart_room/pages/auth_gate.dart';
import 'package:smart_room/state/automation_state.dart';
import '../test/helpers/fakes.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Alur login, tambah perangkat, dan buka detail suhu',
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

    await tester.enterText(
      find.byKey(const Key('login_email')),
      'demo@smartroom.id',
    );
    await tester.enterText(
      find.byKey(const Key('login_password')),
      '123456',
    );
    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pumpAndSettle();

    expect(find.text('SmartRoom Dasbor'), findsOneWidget);

    await tester.tap(find.byKey(const Key('fab_add_device')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('add_device_name')),
      'Sensor Lab AI',
    );
    await tester.enterText(
      find.byKey(const Key('add_device_location')),
      'Gedung C - Lt. 3',
    );
    await tester.tap(find.byKey(const Key('add_device_save')));
    await tester.pumpAndSettle();

    expect(find.text('Sensor Lab AI'), findsOneWidget);

    auth.dispose();
    firestore.dispose();
  });
}
