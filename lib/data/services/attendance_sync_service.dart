
import 'package:dio/dio.dart';
import 'package:flutter_app/core/network/api_contants.dart';

import '../../core/network/dio_client.dart';
import 'attendance_local_service.dart';

class AttendanceSyncService {
  final AttendanceLocalService localService =
      AttendanceLocalService();

  bool _isSyncing = false;

  Future<void> syncPendingEvents() async {
    if (_isSyncing) return;

    _isSyncing = true;

    try {
      // Events are already sorted by timestamp.
      final pendingEvents = localService.getPendingEvents();

      for (final event in pendingEvents) {
        final eventId = event['eventId'].toString();

        try {
          await DioClient.dio.post(
            ApiConstants.attendanceEvents,
            data: {
              'eventId': eventId,
              'eventType': event['eventType'],
              'timestamp': event['timestamp'],
              'latitude': event['latitude'],
              'longitude': event['longitude'],
            },
          );

          // Server accepted the event.
          await localService.updateEventStatus(
            eventId,
            'SYNCED',
          );
        } on DioException catch (e) {
          final statusCode = e.response?.statusCode;

          if (statusCode != null &&
              statusCode >= 400 &&
              statusCode < 500) {
            // Server rejected the event.
            await localService.updateEventStatus(
              eventId,
              'REJECTED',
              rejectionReason:
                  e.response?.data.toString() ??
                      'Rejected by server',
            );
          }

          // Stop here to preserve event order.
          // Network errors/timeouts remain PENDING.
          break;
        } catch (_) {
          // Keep the event PENDING if the result is uncertain.
          break;
        }
      }
    } finally {
      _isSyncing = false;
    }
  }
}
