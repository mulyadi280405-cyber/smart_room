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

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'location': location,
        'temperature': temperature,
        'is_cooler_on': isCoolerOn ? 1 : 0,
        'updated_at': updatedAt.toIso8601String(),
      };

  factory SmartDevice.fromMap(Map<String, Object?> map) => SmartDevice(
        id: map['id'] as String,
        name: map['name'] as String,
        location: map['location'] as String,
        temperature: (map['temperature'] as num).toDouble(),
        isCoolerOn: (map['is_cooler_on'] as int) == 1,
        updatedAt: DateTime.tryParse(map['updated_at'] as String? ?? '') ??
            DateTime.now(),
      );

  Map<String, dynamic> toFirestore() => {
        'id': id,
        'name': name,
        'location': location,
        'temperature': temperature,
        'isCoolerOn': isCoolerOn,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory SmartDevice.fromFirestore(
    Map<String, dynamic> map, {
    String? docId,
  }) =>
      SmartDevice(
        id: (map['id'] as String?) ?? docId ?? '',
        name: (map['name'] as String?) ?? 'Perangkat',
        location: (map['location'] as String?) ?? '-',
        temperature: (map['temperature'] as num?)?.toDouble() ?? 25.0,
        isCoolerOn: (map['isCoolerOn'] as bool?) ?? false,
        updatedAt: DateTime.tryParse(map['updatedAt'] as String? ?? '') ??
            DateTime.now(),
      );
}
