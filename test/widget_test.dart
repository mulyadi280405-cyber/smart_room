import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:smart_room/main.dart';
import 'package:smart_room/state/automation_state.dart';
import 'package:smart_room/state/theme_state.dart';
import 'helpers/fakes.dart';

void main() {
  testWidgets('WelcomePage tampil dan navigasi ke DashboardPage berjalan',
      (tester) async {
    final storage = FakeSettingsStorage();
    final db = FakeDatabaseHelper();
    final theme = ThemeState(storage);
    final automation = AutomationState(storage: storage, db: db);
    await automation.load();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: theme),
          ChangeNotifierProvider.value(value: automation),
        ],
        child: const SmartRoomApp(),
      ),
    );

    expect(find.text('SmartRoom'), findsOneWidget);
    await tester.tap(find.byKey(const Key('welcome_login')));
    await tester.pumpAndSettle();

    expect(find.text('SmartRoom Dasbor'), findsOneWidget);
    expect(find.text('Sensor Lab RPL'), findsOneWidget);
  });
}
