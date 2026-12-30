
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/services/attendance_action_service.dart';

final attendanceActionServiceProvider =
    Provider<AttendanceActionService>((ref) {
  return AttendanceActionService();
});

final attendanceActionProvider =
    Provider<AttendanceActionService>((ref) {
  return ref.watch(attendanceActionServiceProvider);
});
