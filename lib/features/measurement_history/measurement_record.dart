class MeasurementRecord {
  const MeasurementRecord({
    required this.id,
    required this.method,
    required this.completedAt,
    this.data = const {},
  });

  final String id;
  final String method;
  final DateTime completedAt;

  /// JSON-compatible measurement settings and results supplied by the runner.
  final Map<String, dynamic> data;

  Map<String, dynamic> toJson() => {
    'id': id,
    'method': method,
    'completedAt': completedAt.toIso8601String(),
    'data': data,
  };

  factory MeasurementRecord.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    return MeasurementRecord(
      id: json['id'] as String,
      method: json['method'] as String,
      completedAt: DateTime.parse(json['completedAt'] as String),
      data: rawData is Map<String, dynamic>
          ? rawData
          : Map<String, dynamic>.from(rawData as Map),
    );
  }
}
