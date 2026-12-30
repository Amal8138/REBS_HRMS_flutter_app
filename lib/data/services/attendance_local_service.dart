import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';

class AttendanceLocalService {
  final Box<String> pendingBox = Hive.box<String>('pending_attendance');

  final Box<String> cacheBox = Hive.box<String>('attendance_cache');

  Future<void> saveEvent(Map<String, dynamic> event) async {
    final eventId = event['eventId'].toString();

    if (pendingBox.containsKey(eventId)) return;

    await pendingBox.put(eventId, jsonEncode(event));
  }

  Future<void> updateEventStatus(
    String eventId,
    String status, {
    String? rejectionReason,
  }) async {
    final value = pendingBox.get(eventId);
    if (value == null) return;

    final event = Map<String, dynamic>.from(jsonDecode(value));

    event['syncStatus'] = status;

    if (rejectionReason != null) {
      event['rejectionReason'] = rejectionReason;
    }

    await pendingBox.put(eventId, jsonEncode(event));
  }

  List<Map<String, dynamic>> getAllEvents() {
    final events = pendingBox.values
        .map((value) => Map<String, dynamic>.from(jsonDecode(value)))
        .toList();

    events.sort(
      (a, b) => DateTime.parse(
        a['timestamp'],
      ).compareTo(DateTime.parse(b['timestamp'])),
    );

    return events;
  }

  List<Map<String, dynamic>> getPendingEvents() {
    return getAllEvents()
        .where((event) => event['syncStatus'] == 'PENDING')
        .toList();
  }

  Future<void> saveAttendanceCache(List<Map<String, dynamic>> events) async {
    await cacheBox.put('history', jsonEncode(events));
  }

  List<Map<String, dynamic>> getAttendanceCache() {
    final value = cacheBox.get('history');

    if (value == null) return [];

    return List<Map<String, dynamic>>.from(jsonDecode(value));
  }

  int get pendingCount => getPendingEvents().length;

  Future<void> clearAllData() async {
    await pendingBox.clear();
    await cacheBox.clear();
  }
}
