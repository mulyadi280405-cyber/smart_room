class WeatherData {
  final String city;
  final double temperature;
  final int humidity;
  final double windSpeed;
  final String fetchedAt;

  const WeatherData({
    required this.city,
    required this.temperature,
    required this.humidity,
    required this.windSpeed,
    required this.fetchedAt,
  });

  factory WeatherData.fromJson(
    Map<String, dynamic> json, {
    String city = 'Parepare (Kampus ITH)',
  }) {
    final current = json['current'] as Map<String, dynamic>? ?? {};
    return WeatherData(
      city: city,
      temperature: (current['temperature_2m'] as num?)?.toDouble() ?? 0.0,
      humidity: (current['relative_humidity_2m'] as num?)?.toInt() ?? 0,
      windSpeed: (current['wind_speed_10m'] as num?)?.toDouble() ?? 0.0,
      fetchedAt:
          (current['time'] as String?) ?? DateTime.now().toIso8601String(),
    );
  }

  Map<String, dynamic> toJson() => {
        'city': city,
        'temperature_2m': temperature,
        'relative_humidity_2m': humidity,
        'wind_speed_10m': windSpeed,
        'time': fetchedAt,
      };

  Map<String, Object?> toMap() => {
        'id': 1,
        'city': city,
        'temperature': temperature,
        'humidity': humidity,
        'wind_speed': windSpeed,
        'fetched_at': fetchedAt,
      };

  factory WeatherData.fromMap(Map<String, Object?> map) => WeatherData(
        city: map['city'] as String,
        temperature: (map['temperature'] as num).toDouble(),
        humidity: (map['humidity'] as num).toInt(),
        windSpeed: (map['wind_speed'] as num).toDouble(),
        fetchedAt: map['fetched_at'] as String,
      );
}
