import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'pages/welcome_page.dart';
import 'state/automation_state.dart';
import 'state/theme_state.dart';

class AppColors {
  static const Color primary = Color(0xFF0D47A1);
}

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeState()),
        ChangeNotifierProvider(create: (_) => AutomationState()),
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
