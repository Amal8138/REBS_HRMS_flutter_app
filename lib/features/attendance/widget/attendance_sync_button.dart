
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/services/attendance_local_service.dart';
import '../providers/attendance_sync_provider.dart';
import '../providers/attendance_provider.dart';

class AttendanceSyncButton extends ConsumerStatefulWidget {
  const AttendanceSyncButton({super.key});

  @override
  ConsumerState<AttendanceSyncButton> createState() =>
      _AttendanceSyncButtonState();
}

class _AttendanceSyncButtonState
    extends ConsumerState<AttendanceSyncButton> {
  bool isSyncing = false;

  final AttendanceLocalService localService =
      AttendanceLocalService();

  Future<void> syncAttendance() async {
    setState(() => isSyncing = true);

    try {
      await ref
          .read(attendanceSyncProvider)
          .syncPendingEvents();

      ref.invalidate(attendanceProvider);
      await ref.read(attendanceProvider.future);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Attendance sync process completed.'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Sync failed: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => isSyncing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final pendingCount = localService.pendingCount;

    if (pendingCount == 0) {
      return const SizedBox.shrink();
    }

    return ElevatedButton.icon(
      onPressed: isSyncing ? null : syncAttendance,
      icon: isSyncing
          ? const SizedBox(
              height: 18,
              width: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.sync),
      label: Text(
        isSyncing
            ? 'Syncing...'
            : 'Sync Now ($pendingCount)',
      ),
    );
  }
}
