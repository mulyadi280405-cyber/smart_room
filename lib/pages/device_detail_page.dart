import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/smart_device.dart';
import '../state/automation_state.dart';

class DeviceDetailPage extends StatelessWidget {
  final SmartDevice device;
  const DeviceDetailPage({super.key, required this.device});

  @override
  Widget build(BuildContext context) {
    final liveDevice = context.select<AutomationState, SmartDevice>(
      (s) => s.devices.firstWhere(
        (d) => d.id == device.id,
        orElse: () => device,
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(liveDevice.name)),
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
                    style: Theme.of(context).textTheme.displayMedium,
                  ),
                  const SizedBox(height: 8),
                  Chip(
                    label: Text(
                      liveDevice.isCoolerOn
                          ? 'Pendingin AKTIF'
                          : 'Pendingin MATI',
                    ),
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
        ],
      ),
    );
  }
}
