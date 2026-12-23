import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/theme_state.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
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
    );
  }
}
