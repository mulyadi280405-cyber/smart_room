import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/automation_state.dart';
import '../state/theme_state.dart';
import 'automation_page.dart';
import 'device_detail_page.dart';
import 'logs_page.dart';
import 'outdoor_weather_page.dart';
import 'settings_page.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  Future<void> _showAddDeviceDialog(BuildContext context) async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final locationController = TextEditingController();
    final automation = context.read<AutomationState>();

    final added = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Tambah Perangkat Sensor'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Nama Perangkat',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: locationController,
                decoration: const InputDecoration(
                  labelText: 'Lokasi Ruangan',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Lokasi wajib diisi'
                    : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              await automation.addDevice(
                name: nameController.text.trim(),
                location: locationController.text.trim(),
              );
              if (dialogContext.mounted) Navigator.pop(dialogContext, true);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    nameController.dispose();
    locationController.dispose();

    if (added == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Perangkat disimpan ke SQLite')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final devices = context.watch<AutomationState>().devices;
    final setPoint = context.select<AutomationState, double>((s) => s.setPoint);
    final autoOn =
        context.select<AutomationState, bool>((s) => s.automationEnabled);

    return Scaffold(
      appBar: AppBar(
        title: const Text('SmartRoom Dasbor'),
        actions: [
          Selector<AutomationState, int>(
            selector: (context, s) => s.logs.length,
            builder: (context, count, child) => Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Chip(
                avatar: const Icon(Icons.notifications_active, size: 16),
                label: Text('$count'),
                visualDensity: VisualDensity.compact,
              ),
            ),
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Color(0xFF0D47A1)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Icon(Icons.thermostat, color: Colors.white, size: 40),
                  SizedBox(height: 8),
                  Text(
                    'SmartRoom Lab',
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                  Text(
                    'Monitoring & Otomasi Suhu',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.dashboard),
              title: const Text('Dasbor Perangkat'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.tune),
              title: const Text('Aturan Otomasi'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AutomationPage(),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.wb_sunny),
              title: const Text('Cuaca Luar (API)'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const OutdoorWeatherPage(),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.history),
              title: const Text('Log Kejadian'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const LogsPage(),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Pengaturan'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SettingsPage(),
                  ),
                );
              },
            ),
            const Divider(),
            Consumer<ThemeState>(
              builder: (context, theme, child) => SwitchListTile(
                secondary: const Icon(Icons.dark_mode),
                title: const Text('Mode Gelap'),
                value: theme.isDark,
                onChanged: (v) => context.read<ThemeState>().setDark(v),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Perangkat'),
        onPressed: () => _showAddDeviceDialog(context),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        children: [
          Card(
            child: ListTile(
              leading: Icon(
                autoOn ? Icons.auto_mode : Icons.pan_tool,
                color: autoOn ? Colors.green : Colors.orange,
              ),
              title: Text(
                'Otomasi: ${autoOn ? "Aktif" : "Manual"}',
              ),
              subtitle:
                  Text('Set point suhu: ${setPoint.toStringAsFixed(1)} °C'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AutomationPage(),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (devices.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: Text('Belum ada perangkat sensor')),
            )
          else
            ...devices.map(
              (device) => Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor:
                        device.isCoolerOn ? Colors.blue : Colors.grey,
                    child: const Icon(Icons.ac_unit, color: Colors.white),
                  ),
                  title: Text(device.name),
                  subtitle: Text(
                    '${device.location} • Pendingin: ${device.isCoolerOn ? "ON" : "OFF"}',
                  ),
                  trailing: Text(
                    '${device.temperature.toStringAsFixed(1)} °C',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DeviceDetailPage(device: device),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
