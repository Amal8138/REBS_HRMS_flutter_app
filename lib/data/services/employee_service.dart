import 'package:dio/dio.dart';
import 'package:flutter_app/core/network/api_contants.dart';
import 'package:flutter_app/data/model/employee_model.dart';

import '../../core/network/dio_client.dart';
class EmployeeService {
  Future<EmployeeModel> getEmployee() async {
    try {
      print('EMPLOYEE API: Request started');

      final response = await DioClient.dio.get(
        ApiConstants.employee,
      );

      print('EMPLOYEE API STATUS: ${response.statusCode}');
      print('EMPLOYEE API DATA: ${response.data}');

      final employeeJson = response.data['data'];

      return EmployeeModel.fromJson(employeeJson);
    } on DioException catch (e) {
      print('DIO ERROR TYPE: ${e.type}');
      print('DIO ERROR MESSAGE: ${e.message}');
      print('DIO ERROR RESPONSE: ${e.response?.data}');

      rethrow;
    } catch (e) {
      print('EMPLOYEE ERROR: $e');
      rethrow;
    }
  }
}