class IncidentReport {
  final int? id;
  final String title;
  final String body;
  final String createdAt;
  final bool synced;

  const IncidentReport({
    this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    this.synced = false,
  });

  factory IncidentReport.fromJson(Map<String, dynamic> json) => IncidentReport(
        id: (json['id'] as num?)?.toInt(),
        title: (json['title'] as String?) ?? '',
        body: (json['body'] as String?) ?? '',
        createdAt: DateTime.now().toIso8601String(),
        synced: true,
      );

  Map<String, dynamic> toJson() => {
        'userId': 1,
        'title': title,
        'body': body,
      };

  Map<String, Object?> toMap() => {
        'id': id,
        'title': title,
        'body': body,
        'created_at': createdAt,
        'synced': synced ? 1 : 0,
      };

  factory IncidentReport.fromMap(Map<String, Object?> map) => IncidentReport(
        id: map['id'] as int?,
        title: map['title'] as String,
        body: map['body'] as String,
        createdAt: map['created_at'] as String,
        synced: (map['synced'] as int) == 1,
      );
}
