import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/auth_user.dart';
import '../services/auth_service.dart';
import '../services/fcm_service.dart';
import '../state/automation_state.dart';
import 'dashboard_page.dart';
import 'login_page.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = context.read<AuthService>();

    return StreamBuilder<AuthUser?>(
      stream: authService.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = snapshot.data;
        if (user == null) {
          return const LoginPage();
        }

        return _AuthenticatedShell(user: user);
      },
    );
  }
}

class _AuthenticatedShell extends StatefulWidget {
  const _AuthenticatedShell({required this.user});

  final AuthUser user;

  @override
  State<_AuthenticatedShell> createState() => _AuthenticatedShellState();
}

class _AuthenticatedShellState extends State<_AuthenticatedShell> {
  late final AutomationState _automation;
  late final FcmService _fcm;

  @override
  void initState() {
    super.initState();
    _automation = context.read<AutomationState>();
    _fcm = context.read<FcmService>();
    _connectUser(widget.user);
  }

  @override
  void didUpdateWidget(covariant _AuthenticatedShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user.uid != widget.user.uid) {
      _connectUser(widget.user);
    }
  }

  void _connectUser(AuthUser user) {
    _automation.attachUser(user.uid);
    _fcm.initForUser(
      user.uid,
      onForegroundMessage: (title, body) {
        _automation.recordLog(
          deviceName: 'Notifikasi FCM',
          temperature: _automation.averageRoomTemperature,
          message: '$title: $body',
          isAlert: true,
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$title - $body')),
        );
      },
    );
  }

  @override
  void dispose() {
    _automation.detachUser(notify: false);
    _fcm.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DashboardPage(user: widget.user);
  }
}
