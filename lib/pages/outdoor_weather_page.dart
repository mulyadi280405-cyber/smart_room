import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/incident_report.dart';
import '../services/smart_room_repository.dart';
import '../state/automation_state.dart';
import 'create_report_page.dart';

class OutdoorWeatherPage extends StatefulWidget {
  const OutdoorWeatherPage({super.key, this.repository});

  final SmartRoomRepository? repository;

  @override
  State<OutdoorWeatherPage> createState() => _OutdoorWeatherPageState();
}

class _OutdoorWeatherPageState extends State<OutdoorWeatherPage> {
  late final SmartRoomRepository _repo;
  late Future<WeatherResult> _futureWeather;
  List<IncidentReport> _pendingReports = [];
  bool _syncing = false;

  @override
  void initState() {
    super.initState();
    _repo = widget.repository ?? SmartRoomRepository();
    _futureWeather = _repo.loadOutdoorWeather();
    _loadPending();
  }

  Future<void> _loadPending() async {
    final items = await _repo.getPendingReports();
    if (!mounted) return;
    setState(() => _pendingReports = items);
  }

  void _reload() {
    setState(() {
      _futureWeather = _repo.loadOutdoorWeather();
    });
    _loadPending();
  }

  Future<void> _sync() async {
    final messenger = ScaffoldMessenger.of(context);
    final automation = context.read<AutomationState>();
    setState(() => _syncing = true);
    try {
      final count = await _repo.syncPendingReports();
      automation.recordLog(
        deviceName: 'Sistem Sinkronisasi',
        temperature: automation.averageRoomTemperature,
        message: '$count draf laporan insiden berhasil disinkronkan ke server.',
      );
      messenger.showSnackBar(
        SnackBar(content: Text('$count draf laporan berhasil disinkronkan')),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Sinkronisasi gagal: $e')),
      );
    }
    if (!mounted) return;
    setState(() => _syncing = false);
    _loadPending();
  }

  @override
  Widget build(BuildContext context) {
    final avgRoomTemp = context.select<AutomationState, double>(
      (s) => s.averageRoomTemperature,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cuaca Luar (API)'),
        actions: [
          if (_pendingReports.isNotEmpty)
            IconButton(
              tooltip: 'Sinkronkan ${_pendingReports.length} draf laporan',
              onPressed: _syncing ? null : _sync,
              icon: Badge(
                label: Text('${_pendingReports.length}'),
                child: const Icon(Icons.cloud_upload),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add_comment),
        label: const Text('Kirim Laporan'),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CreateReportPage(repository: _repo),
            ),
          );
          _loadPending();
        },
      ),
      body: FutureBuilder<WeatherResult>(
        future: _futureWeather,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.cloud_off, size: 48, color: Colors.red),
                    const SizedBox(height: 12),
                    Text(
                      'Gagal memuat cuaca luar:\n${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _reload,
                      child: const Text('Coba lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          final result = snapshot.data;
          if (result == null) {
            return const Center(child: Text('Data cuaca kosong'));
          }

          final weather = result.weather;
          final delta = weather.temperature - avgRoomTemp;

          return Column(
            children: [
              if (result.fromCache)
                MaterialBanner(
                  leading: const Icon(Icons.cloud_off),
                  content: const Text(
                    'Mode offline: menampilkan data cuaca tersimpan',
                  ),
                  actions: [
                    TextButton(
                      onPressed: _reload,
                      child: const Text('Coba lagi'),
                    ),
                  ],
                ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    _reload();
                    try {
                      await _futureWeather;
                    } catch (_) {}
                  },
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.location_on, size: 18),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      weather.city,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                '${weather.temperature.toStringAsFixed(1)} °C',
                                style: Theme.of(context).textTheme.displayMedium,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Kelembapan: ${weather.humidity}%  •  '
                                'Angin: ${weather.windSpeed.toStringAsFixed(1)} km/j',
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Pembaruan Open-Meteo: ${weather.fetchedAt}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.compare_arrows),
                          title: const Text('Perbandingan Suhu Ruangan'),
                          subtitle: Text(
                            'Rata-rata ruangan: ${avgRoomTemp.toStringAsFixed(1)} °C\n'
                            'Selisih (Luar - Dalam): ${delta >= 0 ? "+" : ""}${delta.toStringAsFixed(1)} °C',
                          ),
                          isThreeLine: true,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Draf Laporan Menunggu Sinkronisasi (${_pendingReports.length})',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      if (_pendingReports.isEmpty)
                        const Card(
                          child: ListTile(
                            leading: Icon(Icons.check_circle_outline),
                            title: Text('Semua laporan sudah tersinkron'),
                            subtitle: Text(
                              'Laporan yang dibuat saat offline akan muncul di sini.',
                            ),
                          ),
                        )
                      else
                        ..._pendingReports.map(
                          (report) => Card(
                            child: ListTile(
                              leading: const Icon(Icons.pending_actions),
                              title: Text(report.title),
                              subtitle: Text(
                                report.body,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
