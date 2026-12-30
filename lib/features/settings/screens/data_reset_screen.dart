import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_app/features/attendance/providers/attendance_provider.dart';
import 'package:flutter_app/features/leave/provider/leave_provider.dart';
import 'package:flutter_app/features/settings/screens/api_settings_screen.dart';
import 'package:flutter_app/features/settings/screens/office_location_settings_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../../../data/services/attendance_local_service.dart';
import '../../../../data/services/leave_local_service.dart';

class DataResetScreen extends ConsumerStatefulWidget {
  const DataResetScreen({super.key});

  @override
  ConsumerState<DataResetScreen> createState() => _DataResetScreenState();
}

class _DataResetScreenState extends ConsumerState<DataResetScreen> {
  bool isProcessing = false;

  final attendanceLocal = AttendanceLocalService();
  final leaveLocal = LeaveLocalService();

  static const primary = Color(0xFF3457D5);
  static const dark = Color(0xFF172554);

  Future<void> confirmReset(String type) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Confirm Data Reset',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(
          type == 'ATTENDANCE'
              ? 'All attendance records will be permanently deleted from the server and this device.'
              : type == 'LEAVE'
              ? 'All leave requests will be permanently deleted from the server and this device.'
              : 'All attendance records and leave requests will be permanently deleted from the server and this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete Data'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await performReset(type);
    }
  }

  Future<void> performReset(String type) async {
    setState(() => isProcessing = true);

    try {
      if (type == 'ATTENDANCE' || type == 'ALL') {
        await DioClient.dio.delete('/attendance/clear');
        await attendanceLocal.clearAllData();
      }

      if (type == 'LEAVE' || type == 'ALL') {
        await DioClient.dio.delete('/leave/clear');
        await leaveLocal.clearAllData();
      }

      ref.invalidate(attendanceProvider);
      ref.invalidate(leaveBalanceProvider);
      ref.invalidate(leaveRequestsProvider);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Data cleared successfully!'),
          backgroundColor: Color(0xFF15803D),
        ),
      );
    } on DioException catch (e) {
      if (!mounted) return;

      final response = e.response?.data;
      final message = response is Map
          ? response['message']?.toString() ?? 'Unable to clear data.'
          : 'Server connection failed. Please try again.';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Reset failed: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isProcessing = false);
      }
    }
  }

  Widget resetCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE8ECF5)),
      ),
      child: Material(
        child: ListTile(
          contentPadding: const EdgeInsets.all(16),
          leading: Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              color: color.withOpacity(0.10),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color),
          ),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, color: dark),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Text(
              subtitle,
              style: const TextStyle(fontSize: 12, color: Color(0xFF8993A8)),
            ),
          ),
          trailing: const Icon(
            Icons.chevron_right_rounded,
            color: Color(0xFF8993A8),
          ),
          onTap: isProcessing ? null : onTap,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FC),
      appBar: AppBar(
        title: const Text(
          'Data Management',
          style: TextStyle(fontWeight: FontWeight.bold, color: dark),
        ),
        backgroundColor: Colors.white,
        foregroundColor: dark,
        elevation: 0,
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFFED7AA)),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      color: Color(0xFFD97706),
                      size: 26,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Warning: Deleted data cannot be recovered. Make sure you really want to reset the selected records.',
                        style: TextStyle(
                          color: Color(0xFF92400E),
                          fontSize: 13,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              resetCard(
                icon: Icons.cloud_sync_rounded,
                title: 'API Base URL',
                subtitle: 'View or change backend server URL',
                color: const Color(0xFF3457D5),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ApiSettingsScreen(),
                    ),
                  );
                },
              ),

              resetCard(
                icon: Icons.location_on_rounded,
                title: 'Office Location',
                subtitle: 'Manage office coordinates and attendance radius',
                color: const Color(0xFF0D9488),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const OfficeLocationSettingsScreen(),
                    ),
                  );
                },
              ),

              const SizedBox(height: 28),

              const Text(
                'Individual Reset',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: dark,
                ),
              ),

              const SizedBox(height: 14),

              resetCard(
                icon: Icons.access_time_rounded,
                title: 'Clear Attendance',
                subtitle: 'Delete attendance records from server and device',
                color: primary,
                onTap: () => confirmReset('ATTENDANCE'),
              ),

              resetCard(
                icon: Icons.event_busy_rounded,
                title: 'Clear Leave Requests',
                subtitle: 'Delete leave requests from server and device',
                color: Colors.orange,
                onTap: () => confirmReset('LEAVE'),
              ),

              const SizedBox(height: 18),

              const Text(
                'Complete Reset',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: dark,
                ),
              ),

              const SizedBox(height: 14),

              resetCard(
                icon: Icons.delete_forever_rounded,
                title: 'Reset All Data',
                subtitle: 'Delete all attendance and leave records',
                color: Colors.red,
                onTap: () => confirmReset('ALL'),
              ),
            ],
          ),

          if (isProcessing)
            Container(
              color: Colors.black.withOpacity(0.25),
              child: const Center(
                child: CircularProgressIndicator(color: primary),
              ),
            ),
        ],
      ),
    );
  }
}
