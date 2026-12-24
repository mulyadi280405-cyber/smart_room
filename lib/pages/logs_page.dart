import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/automation_state.dart';

class LogsPage extends StatefulWidget {
  const LogsPage({super.key});

  @override
  State<LogsPage> createState() => _LogsPageState();
}

class _LogsPageState extends State<LogsPage> {
  String _query = '';
  bool _onlyAlert = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Log Kejadian'),
        actions: [
          IconButton(
            tooltip: 'Hanya peringatan suhu',
            icon: Icon(_onlyAlert ? Icons.filter_alt : Icons.filter_alt_off),
            onPressed: () => setState(() => _onlyAlert = !_onlyAlert),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Cari perangkat atau pesan log',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) =>
                  setState(() => _query = value.trim().toLowerCase()),
            ),
          ),
          Expanded(
            child: Consumer<AutomationState>(
              builder: (context, state, child) {
                if (state.logs.isEmpty) {
                  return const Center(child: Text('Belum ada log kejadian'));
                }

                final filtered = state.logs.where((log) {
                  if (_onlyAlert && !log.isAlert) return false;
                  if (_query.isEmpty) return true;
                  return log.deviceName.toLowerCase().contains(_query) ||
                      log.message.toLowerCase().contains(_query);
                }).toList();

                if (filtered.isEmpty) {
                  return const Center(
                    child: Text('Tidak ada log yang cocok dengan filter'),
                  );
                }

                return ListView.separated(
                  itemCount: filtered.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final log = filtered[index];
                    return ListTile(
                      leading: Icon(
                        log.isAlert ? Icons.warning_amber : Icons.info_outline,
                        color: log.isAlert ? Colors.red : Colors.blue,
                      ),
                      title: Text(
                        '${log.deviceName} (${log.temperature.toStringAsFixed(1)} °C)',
                      ),
                      subtitle: Text(log.message),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
