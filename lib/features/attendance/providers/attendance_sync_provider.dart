
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/services/attendance_sync_service.dart';

final attendanceSyncServiceProvider =
    Provider<AttendanceSyncService>((ref) {
  return AttendanceSyncService();
});

final attendanceSyncProvider =
    Provider<AttendanceSyncService>((ref) {
  return ref.watch(attendanceSyncServiceProvider);
});
