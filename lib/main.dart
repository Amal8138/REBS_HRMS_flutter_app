
import 'package:flutter/material.dart';
import 'package:flutter_app/core/network/dio_client.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'features/dashboard/screens/dashboard_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();

  // Open local storage boxes
  await Hive.openBox<String>('pending_attendance');
  await Hive.openBox<String>('attendance_cache');
  await Hive.openBox<String>('leave_requests_cache');
  await Hive.openBox<String>('api_settings');

  await DioClient.initialize();

  runApp(
    const ProviderScope(
      child: RebsHrmsApp(),
    ),
  );
}

class RebsHrmsApp extends StatelessWidget {
  const RebsHrmsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'REBS HRMS',
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
      ),
      home: const DashboardScreen(),
    );
  }
}
