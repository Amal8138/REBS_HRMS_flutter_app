
import 'package:flutter_app/data/model/attendance_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/services/attendance_service.dart';
import '../../../data/services/attendance_local_service.dart';

final attendanceServiceProvider = Provider<AttendanceService>((ref) {
  return AttendanceService();
});

final attendanceLocalServiceProvider =
    Provider<AttendanceLocalService>((ref) {
  return AttendanceLocalService();
});

final attendanceProvider =
    FutureProvider<List<AttendanceModel>>((ref) async {
  final service = ref.watch(attendanceServiceProvider);
  final localService = ref.watch(attendanceLocalServiceProvider);

  List<AttendanceModel> serverEvents = [];

  try {
    serverEvents = await service.getAttendanceHistory();

    await localService.saveAttendanceCache(
      serverEvents.map((event) => event.toJson()).toList(),
    );
  } catch (_) {
    // If API fails, use locally cached attendance history.
    final cachedEvents = localService.getAttendanceCache();

    serverEvents = cachedEvents
        .map((event) => AttendanceModel.fromJson(event))
        .toList();
  }

  // Combine server events and local events using eventId.
  final Map<String, AttendanceModel> combined = {
    for (final event in serverEvents) event.eventId: event,
  };

  final localEvents = localService.getAllEvents();

  for (final json in localEvents) {
    final event = AttendanceModel.fromJson(json);
    combined[event.eventId] = event;
  }

  final result = combined.values.toList();

  result.sort(
    (a, b) => b.timestamp.compareTo(a.timestamp),
  );

  return result;
});
