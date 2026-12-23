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
}
