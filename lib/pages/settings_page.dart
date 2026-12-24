import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/automation_state.dart';
import '../state/theme_state.dart';
import '../storage/database_helper.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key, this.db});

  final DatabaseHelper? db;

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
      const SnackBar(content: Text('Preferensi set point dikembalikan ke default')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final setPoint = context.select<AutomationState, double>((s) => s.setPoint);

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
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
            subtitle: Text('${setPoint.toStringAsFixed(1)} °C (shared_preferences)'),
          ),
          ListTile(
            leading: const Icon(Icons.devices),
            title: const Text('Cache Perangkat (SQLite)'),
            subtitle: Text('$_cachedDevices perangkat tersimpan'),
          ),
          ListTile(
            leading: const Icon(Icons.wb_cloudy),
            title: const Text('Cache Cuaca Open-Meteo (SQLite)'),
            subtitle: Text(_hasWeatherCache ? 'Tersedia untuk mode offline' : 'Kosong'),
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
        ],
      ),
    );
  }
}
