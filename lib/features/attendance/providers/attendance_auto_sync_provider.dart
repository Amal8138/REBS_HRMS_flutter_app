import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'connectivity_provider.dart';
import 'attendance_sync_provider.dart';
import 'attendance_provider.dart';

final attendanceAutoSyncProvider = Provider<void>((ref) {
  ref.listen<AsyncValue<bool>>(
    connectivityProvider,
    (previous, next) {
      next.whenData((isConnected) {
        if (!isConnected) return;

        unawaited(() async {
          try {
            await ref
                .read(attendanceSyncProvider)
                .syncPendingEvents();

            ref.invalidate(attendanceProvider);

            print('AUTO SYNC COMPLETED');
          } catch (e) {
            print('AUTO SYNC ERROR: $e');
          }
        }());
      });
    },
  );
});