import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/automation_state.dart';

class AutomationPage extends StatelessWidget {
  const AutomationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Aturan Otomasi')),
      body: Consumer<AutomationState>(
        builder: (context, state, child) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SwitchListTile(
              title: const Text('Aktifkan Otomasi Pendingin'),
              subtitle: const Text(
                'Pendingin menyala otomatis jika suhu ruangan melebihi set point. '
                'Pengaturan disimpan permanen di perangkat dan cloud.',
              ),
              value: state.automationEnabled,
              onChanged: (v) =>
                  context.read<AutomationState>().setAutomationEnabled(v),
            ),
            const Divider(),
            ListTile(
              title: const Text('Set Point Suhu'),
              trailing: Text(
                '${state.setPoint.toStringAsFixed(1)} °C',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            Slider(
              min: 16,
              max: 35,
              divisions: 38,
              value: state.setPoint.clamp(16.0, 35.0),
              label: '${state.setPoint.toStringAsFixed(1)} °C',
              onChanged: (v) => context.read<AutomationState>().setSetPoint(v),
            ),
          ],
        ),
      ),
    );
  }
}
