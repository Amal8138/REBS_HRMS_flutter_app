
class AttendanceModel {
  final String eventId;
  final String eventType;
  final DateTime timestamp;
  final double latitude;
  final double longitude;
  final String status;

  AttendanceModel({
    required this.eventId,
    required this.eventType,
    required this.timestamp,
    required this.latitude,
    required this.longitude,
    required this.status,
  });

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    return AttendanceModel(
      eventId: json['eventId']?.toString() ?? '',
      eventType: json['eventType']?.toString() ?? '',
      timestamp: DateTime.parse(json['timestamp'].toString()),
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      status: (json['syncStatus'] ?? json['status'] ?? 'SYNCED').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'eventId': eventId,
      'eventType': eventType,
      'timestamp': timestamp.toUtc().toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
      'status': status,
    };
  }
}
