import 'package:flutter/material.dart';

class OutdoorWeatherPage extends StatelessWidget {
  const OutdoorWeatherPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cuaca Luar (API)')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Integrasi REST API Open-Meteo & Laporan (Tahap 2)',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
