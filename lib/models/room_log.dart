class RoomLog {
  final String id;
  final String deviceName;
  final double temperature;
  final double setPoint;
  final String message;
  final bool isAlert;
  final DateTime createdAt;

  const RoomLog({
    required this.id,
    required this.deviceName,
    required this.temperature,
    required this.setPoint,
    required this.message,
    required this.isAlert,
    required this.createdAt,
  });

  Map<String, dynamic> toFirestore() => {
        'id': id,
        'deviceName': deviceName,
        'temperature': temperature,
        'setPoint': setPoint,
        'message': message,
        'isAlert': isAlert,
        'createdAt': createdAt.toIso8601String(),
      };

  factory RoomLog.fromFirestore(
    Map<String, dynamic> map, {
    String? docId,
  }) =>
      RoomLog(
        id: (map['id'] as String?) ?? docId ?? '',
        deviceName: (map['deviceName'] as String?) ?? 'Sistem',
        temperature: (map['temperature'] as num?)?.toDouble() ?? 0.0,
        setPoint: (map['setPoint'] as num?)?.toDouble() ?? 26.0,
        message: (map['message'] as String?) ?? '',
        isAlert: (map['isAlert'] as bool?) ?? false,
        createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );
}
