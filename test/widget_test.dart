
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:flutter_app/features/dashboard/screens/dashboard_screen.dart';
import 'package:flutter_app/features/dashboard/provider/employee_provider.dart';
import 'package:flutter_app/features/attendance/providers/attendance_provider.dart';
import 'package:flutter_app/features/leave/provider/leave_provider.dart';

import 'package:flutter_app/data/model/employee_model.dart';
import 'package:flutter_app/data/model/attendance_model.dart';
import 'package:flutter_app/data/model/leave_balance_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final tempDir = await Directory.systemTemp.createTemp();

    Hive.init(tempDir.path);

    await Hive.openBox<String>('pending_attendance');
    await Hive.openBox<String>('attendance_cache');
    await Hive.openBox<String>('leave_requests_cache');
  });

  tearDownAll(() async {
    await Hive.close();
  });

  testWidgets(
    'Dashboard displays employee and attendance details',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            employeeProvider.overrideWith(
              (ref) async => EmployeeModel(
                id: 'EMP001',
                name: 'Test Employee',
                department: 'IT',
                designation: 'Flutter Developer',
              ),
            ),

            attendanceProvider.overrideWith(
              (ref) async => <AttendanceModel>[],
            ),

            leaveBalanceProvider.overrideWith(
              (ref) async => LeaveBalanceModel(
                casual: 10,
                sick: 8,
              ),
            ),
          ],
          child: const MaterialApp(
            home: DashboardScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Dashboard title
      expect(find.text('REBS HRMS'), findsOneWidget);

      // Employee details
      expect(find.text('Hello, Test Employee 👋'), findsOneWidget);
      expect(find.text('EMP001'), findsOneWidget);
      expect(find.text('IT'), findsOneWidget);
      expect(find.text('Flutter Developer'), findsOneWidget);

      // Attendance section
      expect(find.text("Today's Attendance"), findsOneWidget);
      expect(find.text('Not Checked In'), findsOneWidget);

      // Scroll to Leave Balance
      await tester.scrollUntilVisible(
        find.text('Leave Balance'),
        300,
      );

      await tester.pumpAndSettle();

      expect(find.text('Leave Balance'), findsOneWidget);
      expect(find.text('10 Days'), findsOneWidget);
      expect(find.text('8 Days'), findsOneWidget);

      // Scroll to Recent Attendance
      await tester.scrollUntilVisible(
        find.text('Recent Attendance'),
        300,
      );

      await tester.pumpAndSettle();

      expect(find.text('Recent Attendance'), findsOneWidget);
      expect(
        find.text('No attendance records found.'),
        findsOneWidget,
      );
    },
  );
}
