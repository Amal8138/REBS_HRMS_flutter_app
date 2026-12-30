
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/attendance_action_provider.dart';
import '../providers/attendance_provider.dart';

class AttendanceActionButtons extends ConsumerStatefulWidget {
  final bool hasCheckedIn;
  final bool hasCheckedOut;

  const AttendanceActionButtons({
    super.key,
    required this.hasCheckedIn,
    required this.hasCheckedOut,
  });

  @override
  ConsumerState<AttendanceActionButtons> createState() =>
      _AttendanceActionButtonsState();
}

class _AttendanceActionButtonsState
    extends ConsumerState<AttendanceActionButtons> {
  bool isSubmitting = false;

  static const Color primary = Color(0xFF3457D5);
  static const Color dark = Color(0xFF172554);

  void showMessage(String message, {bool success = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: success
              ? const Color(0xFF15803D)
              : const Color(0xFFDC2626),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          margin: const EdgeInsets.all(16),
          content: Row(
            children: [
              Icon(
                success ? Icons.check_circle : Icons.error_outline,
                color: Colors.white,
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(message)),
            ],
          ),
        ),
      );
  }

  Future<void> handleAttendance(String eventType) async {
    setState(() => isSubmitting = true);

    try {
      await ref
          .read(attendanceActionProvider)
          .submitAttendance(eventType);

      ref.invalidate(attendanceProvider);

      if (!mounted) return;

      showMessage(
        eventType == 'CHECK_IN'
            ? 'Check-in successful!'
            : 'Check-out successful!',
        success: true,
      );
    } on DioException catch (e) {
      final responseData = e.response?.data;

      final message = responseData is Map
          ? responseData['message']?.toString() ?? 'Attendance failed.'
          : 'Unable to connect to server. Please try again.';

      if (!mounted) return;
      showMessage(message);
    } catch (e) {
      if (!mounted) return;

      showMessage(
        e.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      if (mounted) {
        setState(() => isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCheckOut = widget.hasCheckedIn;
    final background = const Color(0xFFF4F7FF);

    if (widget.hasCheckedOut) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFFF0FDF4),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFBBF7D0)),
        ),
        child: const Row(
          children: [
            Icon(
              Icons.verified_rounded,
              color: Color(0xFF15803D),
              size: 28,
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Attendance Completed',
                    style: TextStyle(
                      color: Color(0xFF166534),
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'You have completed today\'s attendance.',
                    style: TextStyle(
                      color: Color(0xFF4B7B5B),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE8ECF5)),
        boxShadow: [
          BoxShadow(
            color: dark.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isCheckOut ? 'Ready to check out?' : 'Ready to start your day?',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: dark,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            isCheckOut
                ? 'Complete your working hours for today.'
                : 'Mark your attendance when you arrive at office.',
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF8993A8),
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: isSubmitting
                  ? null
                  : () => handleAttendance(
                        isCheckOut ? 'CHECK_OUT' : 'CHECK_IN',
                      ),
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    isCheckOut ? const Color(0xFF172554) : primary,
                disabledBackgroundColor: background,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: isSubmitting
                  ? const SizedBox(
                      height: 23,
                      width: 23,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: primary,
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          isCheckOut
                              ? Icons.logout_rounded
                              : Icons.login_rounded,
                          size: 21,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          isCheckOut ? 'Check Out' : 'Check In',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
