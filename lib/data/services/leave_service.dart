
import 'package:dio/dio.dart';
import 'package:flutter_app/core/network/api_contants.dart';
import 'package:flutter_app/data/model/leave_balance_model.dart';
import 'package:flutter_app/data/model/leave_request_model.dart';

import '../../core/network/dio_client.dart';

class LeaveService {
  // GET Leave Balance
  Future<LeaveBalanceModel> getLeaveBalance() async {
    try {
      final response = await DioClient.dio.get(
        ApiConstants.leaveBalance,
      );

      return LeaveBalanceModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      print('LEAVE BALANCE ERROR: ${e.message}');
      rethrow;
    }
  }

  // GET Leave Requests
  Future<List<LeaveRequestModel>> getLeaveRequests() async {
    try {
      final response = await DioClient.dio.get(
        ApiConstants.leaveRequests,
      );

      final List<dynamic> data = response.data['data'];

      return data
          .map(
            (item) => LeaveRequestModel.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList();
    } on DioException catch (e) {
      print('LEAVE REQUEST ERROR: ${e.message}');
      rethrow;
    }
  }

  // POST Leave Request
  Future<LeaveRequestModel> submitLeaveRequest({
    required String leaveType,
    required String startDate,
    required String endDate,
    required String reason,
  }) async {
    try {
      final response = await DioClient.dio.post(
        ApiConstants.leaveRequests,
        data: {
          'leaveType': leaveType,
          'startDate': startDate,
          'endDate': endDate,
          'reason': reason.trim(),
        },
      );

      return LeaveRequestModel.fromJson(
        Map<String, dynamic>.from(response.data['data']),
      );
    } on DioException catch (e) {
      print('SUBMIT LEAVE ERROR: ${e.response?.data ?? e.message}');
      rethrow;
    }
  }
}
