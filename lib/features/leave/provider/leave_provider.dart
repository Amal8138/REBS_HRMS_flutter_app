import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/model/leave_balance_model.dart';
import '../../../data/model/leave_request_model.dart';
import '../../../data/services/leave_service.dart';
import '../../../data/services/leave_local_service.dart';

final leaveServiceProvider = Provider<LeaveService>((ref) {
  return LeaveService();
});

final leaveLocalServiceProvider = Provider<LeaveLocalService>((ref) {
  return LeaveLocalService();
});

// Leave Balance
final leaveBalanceProvider = FutureProvider<LeaveBalanceModel>((ref) async {
  final service = ref.watch(leaveServiceProvider);
  return service.getLeaveBalance();
});

// Leave Requests with offline cache
final leaveRequestsProvider =
    FutureProvider<List<LeaveRequestModel>>((ref) async {
  final service = ref.watch(leaveServiceProvider);
  final localService = ref.watch(leaveLocalServiceProvider);

  try {
    final requests = await service.getLeaveRequests();

    await localService.saveRequests(requests);

    return requests;
  } catch (e) {
    print('LEAVE REQUEST API FAILED: $e');

    // Use locally saved requests when API fails.
    return localService.getRequests();
  }
});

// Submit Leave Request
final submitLeaveRequestProvider =
    FutureProvider.family<LeaveRequestModel, Map<String, String>>((
      ref,
      data,
    ) async {
      final service = ref.watch(leaveServiceProvider);

      final result = await service.submitLeaveRequest(
        leaveType: data['leaveType']!,
        startDate: data['startDate']!,
        endDate: data['endDate']!,
        reason: data['reason']!,
      );

      ref.invalidate(leaveBalanceProvider);
      ref.invalidate(leaveRequestsProvider);

      return result;
    });
