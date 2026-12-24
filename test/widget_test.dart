import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:smart_room/main.dart';
import 'package:smart_room/models/auth_user.dart';
import 'package:smart_room/services/auth_service.dart';
import 'package:smart_room/services/fcm_service.dart';
import 'package:smart_room/services/firestore_service.dart';
import 'package:smart_room/state/automation_state.dart';
import 'package:smart_room/state/theme_state.dart';
import 'helpers/fakes.dart';

void main() {
  testWidgets('Pengguna terautentikasi langsung melihat Dashboard dan perangkat',
      (tester) async {
    final storage = FakeSettingsStorage();
    final db = FakeDatabaseHelper();
    final firestore = FakeFirestoreService();
    final auth = FakeAuthService(
      initialUser: const AuthUser(
        uid: 'uid-1',
        email: 'mulyadi@kampus.ac.id',
        displayName: 'Mulyadi',
      ),
    );
    final fcm = FakeFcmService();
    final theme = ThemeState(storage);
    final automation =
        AutomationState(storage: storage, db: db, firestore: firestore);
    await automation.load();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<AuthService>.value(value: auth),
          Provider<FirestoreService>.value(value: firestore),
          Provider<FcmService>.value(value: fcm),
          ChangeNotifierProvider.value(value: theme),
          ChangeNotifierProvider.value(value: automation),
        ],
        child: const SmartRoomApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('SmartRoom Dasbor'), findsOneWidget);
    expect(find.text('Sensor Lab RPL'), findsOneWidget);

    await tester.tap(find.text('Sensor Lab RPL'));
    await tester.pumpAndSettle();
    expect(find.text('Simulasi Suhu Sensor'), findsOneWidget);

    auth.dispose();
    firestore.dispose();
  });
}
