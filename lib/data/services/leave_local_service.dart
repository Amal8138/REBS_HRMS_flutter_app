import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';
import '../model/leave_request_model.dart';

class LeaveLocalService {
  final Box<String> box = Hive.box<String>('leave_requests_cache');

  // Save leave requests locally
  Future<void> saveRequests(List<LeaveRequestModel> requests) async {
    final data = requests.map((request) {
      return {
        'id': request.id,
        'employeeId': request.employeeId,
        'leaveType': request.leaveType,
        'startDate': request.startDate,
        'endDate': request.endDate,
        'numberOfDays': request.numberOfDays,
        'reason': request.reason,
        'status': request.status,
        'createdAt': request.createdAt,
      };
    }).toList();

    await box.put('requests', jsonEncode(data));
  }

  // Read cached leave requests
  List<LeaveRequestModel> getRequests() {
    final value = box.get('requests');

    if (value == null) return [];

    final List<dynamic> data = jsonDecode(value);

    return data.map((item) {
      return LeaveRequestModel.fromJson(Map<String, dynamic>.from(item));
    }).toList();
  }

  Future<void> clearAllData() async {
    await box.clear();
  }
}
