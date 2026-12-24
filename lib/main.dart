import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'pages/auth_gate.dart';
import 'services/auth_service.dart';
import 'services/fcm_service.dart';
import 'services/firestore_service.dart';
import 'state/automation_state.dart';
import 'state/theme_state.dart';
import 'storage/settings_storage.dart';

class AppColors {
  static const Color primary = Color(0xFF0D47A1);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  final storage = SettingsStorage();
  final firestoreService = FirestoreService();
  final authService = AuthService(firestore: firestoreService);
  final fcmService = FcmService(firestore: firestoreService);

  final theme = ThemeState(storage);
  final automation = AutomationState(
    storage: storage,
    firestore: firestoreService,
  );
  await Future.wait([theme.load(), automation.load()]);

  runApp(
    MultiProvider(
      providers: [
        Provider<AuthService>.value(value: authService),
        Provider<FirestoreService>.value(value: firestoreService),
        Provider<FcmService>.value(value: fcmService),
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
      home: const AuthGate(),
    );
  }
}
