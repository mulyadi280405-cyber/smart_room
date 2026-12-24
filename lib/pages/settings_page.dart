import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/auth_user.dart';
import '../services/auth_service.dart';
import '../services/fcm_service.dart';
import '../state/automation_state.dart';
import '../state/theme_state.dart';
import '../storage/database_helper.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key, this.db, this.user});

  final DatabaseHelper? db;
  final AuthUser? user;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final DatabaseHelper _db;
  int _cachedDevices = 0;
  int _pendingReports = 0;
  bool _hasWeatherCache = false;

  @override
  void initState() {
    super.initState();
    _db = widget.db ?? DatabaseHelper.instance;
    _loadStats();
  }

  Future<void> _loadStats() async {
    final devices = await _db.countCachedDevices();
    final reports = await _db.countPendingReports();
    final weather = await _db.getCachedWeather();
    if (!mounted) return;
    setState(() {
      _cachedDevices = devices;
      _pendingReports = reports;
      _hasWeatherCache = weather != null;
    });
  }

  Future<void> _clearWeatherCache() async {
    final messenger = ScaffoldMessenger.of(context);
    await _db.clearWeatherCache();
    await _loadStats();
    if (!mounted) return;
    messenger.showSnackBar(
      const SnackBar(content: Text('Cache cuaca lokal berhasil dihapus')),
    );
  }

  Future<void> _resetAutomationPrefs() async {
    final messenger = ScaffoldMessenger.of(context);
    await context.read<AutomationState>().resetPreferences();
    if (!mounted) return;
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Preferensi set point dikembalikan ke default'),
      ),
    );
  }

  Future<void> _copyFcmToken(String token) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: token));
    if (!mounted) return;
    messenger.showSnackBar(
      const SnackBar(content: Text('Token FCM disalin ke clipboard')),
    );
  }

  Future<void> _logout() async {
    final auth = context.read<AuthService>();
    final navigator = Navigator.of(context);
    await auth.signOut();
    if (mounted) {
      navigator.popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final setPoint = context.select<AutomationState, double>((s) => s.setPoint);
    final fcmToken = context.read<FcmService>().lastToken;

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (widget.user != null) ...[
            ListTile(
              leading: const Icon(Icons.account_circle),
              title: Text(widget.user!.displayName ?? 'Akun Firebase'),
              subtitle: Text(widget.user!.email),
            ),
            ListTile(
              leading: const Icon(Icons.notifications_outlined),
              title: const Text('Token Notifikasi FCM'),
              subtitle: Text(
                fcmToken ?? 'Belum tersedia (cek izin notifikasi/koneksi)',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: fcmToken == null
                  ? null
                  : IconButton(
                      tooltip: 'Salin token FCM',
                      icon: const Icon(Icons.copy),
                      onPressed: () => _copyFcmToken(fcmToken),
                    ),
            ),
            const Divider(),
          ],
          Consumer<ThemeState>(
            builder: (context, theme, child) => SwitchListTile(
              secondary: const Icon(Icons.dark_mode),
              title: const Text('Mode Gelap'),
              subtitle: const Text('Tersimpan di shared_preferences'),
              value: theme.isDark,
              onChanged: (v) => context.read<ThemeState>().setDark(v),
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.thermostat),
            title: const Text('Set Point Default'),
            subtitle:
                Text('${setPoint.toStringAsFixed(1)} °C (shared_preferences)'),
          ),
          ListTile(
            leading: const Icon(Icons.devices),
            title: const Text('Cache Perangkat (SQLite)'),
            subtitle: Text('$_cachedDevices perangkat tersimpan'),
          ),
          ListTile(
            leading: const Icon(Icons.wb_cloudy),
            title: const Text('Cache Cuaca Open-Meteo (SQLite)'),
            subtitle:
                Text(_hasWeatherCache ? 'Tersedia untuk mode offline' : 'Kosong'),
          ),
          ListTile(
            leading: const Icon(Icons.cloud_upload),
            title: const Text('Draf Laporan Menunggu Sinkronisasi'),
            subtitle: Text('$_pendingReports draf'),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: _clearWeatherCache,
            child: const Text('Hapus Cache Cuaca Lokal'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: _resetAutomationPrefs,
            child: const Text('Reset Preferensi Otomasi (26.0 °C)'),
          ),
          const SizedBox(height: 16),
          FilledButton.tonalIcon(
            onPressed: _logout,
            icon: const Icon(Icons.logout),
            label: const Text('Keluar dari Akun'),
          ),
        ],
      ),
    );
  }
}
