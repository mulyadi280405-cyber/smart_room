import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/incident_report.dart';
import '../models/weather_data.dart';

class WeatherApiService {
  static const _weatherBaseUrl = 'https://api.open-meteo.com/v1/forecast';
  static const _reportBaseUrl = 'https://jsonplaceholder.typicode.com/posts';

  Future<WeatherData> fetchOutdoorWeather({
    double latitude = -4.0135,
    double longitude = 119.6255,
    String city = 'Parepare (Kampus ITH)',
  }) async {
    final uri = Uri.parse(
      '$_weatherBaseUrl?latitude=$latitude&longitude=$longitude'
      '&current=temperature_2m,relative_humidity_2m,wind_speed_10m',
    );

    final response =
        await http.get(uri).timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('HTTP ${response.statusCode}: gagal mengambil data cuaca');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return WeatherData.fromJson(json, city: city);
  }

  Future<IncidentReport> submitIncidentReport(IncidentReport report) async {
    final response = await http
        .post(
          Uri.parse(_reportBaseUrl),
          headers: {'Content-Type': 'application/json; charset=UTF-8'},
          body: jsonEncode(report.toJson()),
        )
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 201) {
      throw Exception('HTTP ${response.statusCode}: gagal mengirim laporan');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return IncidentReport.fromJson(json);
  }
}
