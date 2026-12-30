
import 'package:dio/dio.dart';
import 'package:flutter_app/core/network/api_contants.dart';
import 'package:flutter_app/data/model/attendance_model.dart';
import 'package:intl/intl.dart';

import '../../core/network/dio_client.dart';

class AttendanceService {
  Future<List<AttendanceModel>> getAttendanceHistory() async {
    try {
      final month = DateFormat('yyyy-MM').format(DateTime.now());

      final response = await DioClient.dio.get(
        ApiConstants.attendance,
        queryParameters: {
          'month': month,
        },
      );

      final List<dynamic> events = response.data['data'];

      return events
          .map((event) => AttendanceModel.fromJson(event))
          .toList();
    } on DioException {
      rethrow;
    } catch (e) {
      throw Exception('Failed to load attendance: $e');
    }
  }
}
