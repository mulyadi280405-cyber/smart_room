import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/automation_state.dart';

class LogsPage extends StatelessWidget {
  const LogsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Log Kejadian')),
      body: Consumer<AutomationState>(
        builder: (context, state, child) {
          if (state.logs.isEmpty) {
            return const Center(child: Text('Belum ada log kejadian'));
          }
          return ListView.separated(
            itemCount: state.logs.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final log = state.logs[index];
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
    );
  }
}
