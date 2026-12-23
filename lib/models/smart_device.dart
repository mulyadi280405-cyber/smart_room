class SmartDevice {
  final String id;
  final String name;
  final String location;
  final double temperature;
  final bool isCoolerOn;
  final DateTime updatedAt;

  const SmartDevice({
    required this.id,
    required this.name,
    required this.location,
    required this.temperature,
    required this.isCoolerOn,
    required this.updatedAt,
  });

  SmartDevice copyWith({
    String? name,
    String? location,
    double? temperature,
    bool? isCoolerOn,
    DateTime? updatedAt,
  }) {
    return SmartDevice(
      id: id,
      name: name ?? this.name,
      location: location ?? this.location,
      temperature: temperature ?? this.temperature,
      isCoolerOn: isCoolerOn ?? this.isCoolerOn,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
