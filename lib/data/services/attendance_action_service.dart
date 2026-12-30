
import 'package:dio/dio.dart';
import 'package:flutter_app/core/network/api_contants.dart';
import 'package:uuid/uuid.dart';
import 'package:geolocator/geolocator.dart';

import '../../core/network/dio_client.dart';
import 'attendance_local_service.dart';

class AttendanceActionService {
  final Uuid uuid = const Uuid();
  final AttendanceLocalService localService =
      AttendanceLocalService();

  Future<Position> getCurrentLocation() async {
    final serviceEnabled =
        await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      throw Exception('Please enable your GPS location.');
    }

    LocationPermission permission =
        await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      throw Exception('Location permission denied.');
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception(
        'Location permission permanently denied. Enable it from app settings.',
      );
    }

    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );
  }

  Future<void> submitAttendance(String eventType) async {
    final position = await getCurrentLocation();

    final event = {
      'eventId': uuid.v4(),
      'eventType': eventType,
      'timestamp': DateTime.now().toUtc().toIso8601String(),
      'latitude': position.latitude,
      'longitude': position.longitude,
      'syncStatus': 'PENDING',
    };

    // Save locally first, so the event survives app restart.
    await localService.saveEvent(event);

    try {
      await DioClient.dio.post(
        ApiConstants.attendanceEvents,
        data: {
          'eventId': event['eventId'],
          'eventType': event['eventType'],
          'timestamp': event['timestamp'],
          'latitude': event['latitude'],
          'longitude': event['longitude'],
        },
      );

      await localService.updateEventStatus(
        event['eventId'].toString(),
        'SYNCED',
      );
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;

      // Server validation errors are not retryable.
      if (statusCode != null &&
          statusCode >= 400 &&
          statusCode < 500) {
        await localService.updateEventStatus(
          event['eventId'].toString(),
          'REJECTED',
          rejectionReason: e.response?.data.toString() ??
              'Attendance rejected by server.',
        );

        rethrow;
      }

      // Network error, timeout or server error:
      // keep the event PENDING for retry with the same eventId.
      return;
    }
  }
}
