
import 'package:flutter_app/data/model/employee_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/services/employee_service.dart';

final employeeServiceProvider = Provider<EmployeeService>((ref) {
  return EmployeeService();
});

final employeeProvider = FutureProvider<EmployeeModel>((ref) async {
  final service = ref.watch(employeeServiceProvider);

  return service.getEmployee();
});
