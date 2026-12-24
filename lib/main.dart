import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'pages/welcome_page.dart';
import 'state/automation_state.dart';
import 'state/theme_state.dart';
import 'storage/settings_storage.dart';

class AppColors {
  static const Color primary = Color(0xFF0D47A1);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = SettingsStorage();
  final theme = ThemeState(storage);
  final automation = AutomationState(storage: storage);
  await Future.wait([theme.load(), automation.load()]);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: theme),
        ChangeNotifierProvider.value(value: automation),
      ],
      child: const SmartRoomApp(),
    ),
  );
}

class SmartRoomApp extends StatelessWidget {
  const SmartRoomApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.select<ThemeState, ThemeMode>((s) => s.mode);

    return MaterialApp(
      title: 'SmartRoom',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: AppColors.primary,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: AppColors.primary,
        brightness: Brightness.dark,
      ),
      themeMode: themeMode,
      home: const WelcomePage(),
    );
  }
}
