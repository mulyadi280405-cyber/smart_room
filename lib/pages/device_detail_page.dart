import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/smart_device.dart';
import '../state/automation_state.dart';
import 'create_report_page.dart';

class DeviceDetailPage extends StatelessWidget {
  final SmartDevice device;
  const DeviceDetailPage({super.key, required this.device});

  Future<void> _confirmDelete(BuildContext context, SmartDevice target) async {
    final automation = context.read<AutomationState>();
    final navigator = Navigator.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Perangkat'),
        content: Text('Hapus ${target.name} dari daftar monitoring?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await automation.deleteDevice(target.id);
      if (context.mounted) navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final liveDevice = context.select<AutomationState, SmartDevice>(
      (s) => s.devices.firstWhere(
        (d) => d.id == device.id,
        orElse: () => device,
      ),
    );
    final setPoint = context.select<AutomationState, double>((s) => s.setPoint);
    final isOverheated = liveDevice.temperature > setPoint;

    return Scaffold(
      appBar: AppBar(
        title: Text(liveDevice.name),
        actions: [
          IconButton(
            tooltip: 'Hapus perangkat',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _confirmDelete(context, liveDevice),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(liveDevice.location),
                  const SizedBox(height: 8),
                  Text(
                    '${liveDevice.temperature.toStringAsFixed(1)} °C',
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(
                          color: isOverheated ? Colors.red : null,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      Chip(
                        label: Text(
                          liveDevice.isCoolerOn
                              ? 'Pendingin AKTIF'
                              : 'Pendingin MATI',
                        ),
                      ),
                      Chip(
                        label: Text(
                          'Set Point: ${setPoint.toStringAsFixed(1)} °C',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Simulasi Suhu Sensor',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Slider(
            key: const Key('temp_slider'),
            min: 16,
            max: 40,
            divisions: 48,
            value: liveDevice.temperature.clamp(16.0, 40.0),
            label: '${liveDevice.temperature.toStringAsFixed(1)} °C',
            onChanged: (val) => context
                .read<AutomationState>()
                .updateDeviceTemperature(liveDevice.id, val),
          ),
          SwitchListTile(
            title: const Text('Saklar Pendingin Manual'),
            value: liveDevice.isCoolerOn,
            onChanged: (val) => context
                .read<AutomationState>()
                .toggleCoolerManual(liveDevice.id, val),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            icon: const Icon(Icons.report_problem_outlined),
            label: const Text('Laporkan Insiden Suhu (API)'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CreateReportPage(
                  initialTitle: 'Insiden Suhu: ${liveDevice.name}',
                  initialBody:
                      'Suhu ruangan di ${liveDevice.location} terpantau '
                      '${liveDevice.temperature.toStringAsFixed(1)} °C '
                      '(set point ${setPoint.toStringAsFixed(1)} °C).',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
