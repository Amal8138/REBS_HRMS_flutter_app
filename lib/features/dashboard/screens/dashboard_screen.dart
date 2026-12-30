import 'package:flutter/material.dart';
import 'package:flutter_app/data/model/attendance_model.dart';
import 'package:flutter_app/features/attendance/providers/attendance_auto_sync_provider.dart';
import 'package:flutter_app/features/attendance/providers/attendance_provider.dart';
import 'package:flutter_app/features/attendance/widget/attendance_action_buttons.dart';
import 'package:flutter_app/features/attendance/widget/attendance_sync_button.dart';
import 'package:flutter_app/features/dashboard/provider/employee_provider.dart';
import 'package:flutter_app/features/leave/provider/leave_provider.dart';
import 'package:flutter_app/features/leave/screens/leave_request_screen.dart';
import 'package:flutter_app/features/leave/screens/leave_history_screen.dart';
import 'package:flutter_app/features/settings/screens/data_reset_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

const Color primaryColor = Color(0xFF3157D5);
const Color backgroundColor = Color(0xFFF5F7FC);
const Color textColor = Color(0xFF17233C);
const Color mutedColor = Color(0xFF7B8498);

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  String formatDuration(Duration duration) {
    return '${duration.inHours}h ${duration.inMinutes.remainder(60)}m';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final employeeState = ref.watch(employeeProvider);
    final attendanceState = ref.watch(attendanceProvider);
    final leaveState = ref.watch(leaveBalanceProvider);

    ref.watch(attendanceAutoSyncProvider);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'REBS HRMS',
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.w800,
            fontSize: 21,
            letterSpacing: 0.5,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_rounded),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DataResetScreen()),
              );
            },
          ),
        ],
      ),
      body: employeeState.when(
        loading: () => const _LoadingView(),
        error: (error, stack) => _ErrorView(
          message: 'Unable to load employee details.',
          onRetry: () => ref.invalidate(employeeProvider),
        ),
        data: (employee) {
          return attendanceState.when(
            loading: () => const _LoadingView(),
            error: (error, stack) => _ErrorView(
              message: 'Unable to load attendance records.',
              onRetry: () => ref.invalidate(attendanceProvider),
            ),
            data: (events) {
              final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

              final todayEvents = events.where((event) {
                return DateFormat(
                      'yyyy-MM-dd',
                    ).format(event.timestamp.toLocal()) ==
                    today;
              }).toList();

              AttendanceModel? checkIn;
              AttendanceModel? checkOut;

              for (final event in todayEvents) {
                if (event.eventType == 'CHECK_IN') {
                  checkIn = event;
                } else if (event.eventType == 'CHECK_OUT') {
                  checkOut = event;
                }
              }

              final now = DateTime.now();

              String status = 'Not Checked In';

              if (checkIn != null && checkOut == null) {
                status = 'Currently Working';
              } else if (checkIn != null && checkOut != null) {
                status = 'Day Completed';
              }

              Duration duration = Duration.zero;

              if (checkIn != null) {
                duration = (checkOut?.timestamp ?? now).difference(
                  checkIn.timestamp,
                );
              }

              final latestEvents = [...events]
                ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

              return RefreshIndicator(
                color: primaryColor,
                onRefresh: () async {
                  ref.invalidate(employeeProvider);
                  ref.invalidate(attendanceProvider);
                  ref.invalidate(leaveBalanceProvider);
                },
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 30),
                  children: [
                    Text(
                      DateFormat('EEEE, dd MMMM yyyy').format(DateTime.now()),
                      style: const TextStyle(
                        color: mutedColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Hello, ${employee.name} 👋',
                      style: const TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                        color: textColor,
                      ),
                    ),

                    const SizedBox(height: 5),

                    const Text(
                      'Here is your work overview.',
                      style: TextStyle(color: mutedColor, fontSize: 14),
                    ),

                    const SizedBox(height: 22),

                    // Employee profile card
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF263FAD), Color(0xFF5378F0)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [
                          BoxShadow(
                            color: primaryColor.withOpacity(0.20),
                            blurRadius: 18,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                height: 48,
                                width: 48,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.18),
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                child: const Icon(
                                  Icons.person_rounded,
                                  color: Colors.white,
                                  size: 28,
                                ),
                              ),
                              const SizedBox(width: 13),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      employee.name,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 17,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      employee.designation,
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.verified_rounded,
                                color: Colors.white70,
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          const Divider(color: Colors.white24),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _ProfileInfo(
                                  label: 'EMPLOYEE ID',
                                  value: employee.id,
                                ),
                              ),
                              Expanded(
                                child: _ProfileInfo(
                                  label: 'DEPARTMENT',
                                  value: employee.department,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 25),

                    _SectionTitle(
                      title: "Today's Attendance",
                      subtitle: 'Your daily work activity',
                    ),

                    const SizedBox(height: 13),

                    Container(
                      padding: const EdgeInsets.all(19),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFEAEDF4)),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                height: 11,
                                width: 11,
                                decoration: BoxDecoration(
                                  color: checkIn != null
                                      ? (checkOut != null
                                            ? Colors.blue
                                            : Colors.green)
                                      : Colors.orange,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 9),
                              Expanded(
                                child: Text(
                                  status,
                                  style: const TextStyle(
                                    color: textColor,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.access_time_rounded,
                                color: primaryColor,
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(
                                child: _AttendanceInfo(
                                  icon: Icons.login_rounded,
                                  title: 'CHECK IN',
                                  value: checkIn == null
                                      ? '--:--'
                                      : DateFormat(
                                          'hh:mm a',
                                        ).format(checkIn.timestamp.toLocal()),
                                  color: Colors.green,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _AttendanceInfo(
                                  icon: Icons.logout_rounded,
                                  title: 'CHECK OUT',
                                  value: checkOut == null
                                      ? '--:--'
                                      : DateFormat(
                                          'hh:mm a',
                                        ).format(checkOut.timestamp.toLocal()),
                                  color: Colors.deepOrange,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 17),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF3F6FF),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.hourglass_bottom_rounded,
                                  color: primaryColor,
                                ),
                                const SizedBox(width: 12),
                                const Expanded(
                                  child: Text(
                                    'Working Duration',
                                    style: TextStyle(
                                      color: mutedColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Text(
                                  formatDuration(duration),
                                  style: const TextStyle(
                                    color: primaryColor,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 15),

                    AttendanceActionButtons(
                      hasCheckedIn: checkIn != null,
                      hasCheckedOut: checkOut != null,
                    ),

                    const SizedBox(height: 8),

                    const AttendanceSyncButton(),

                    const SizedBox(height: 25),

                    _SectionTitle(
                      title: 'Leave Balance',
                      subtitle: 'Your available leave days',
                    ),

                    const SizedBox(height: 13),

                    leaveState.when(
                      loading: () => const _SmallLoader(),
                      error: (error, stack) => _InlineError(
                        message: 'Leave balance unavailable',
                        onRetry: () => ref.invalidate(leaveBalanceProvider),
                      ),
                      data: (balance) => Row(
                        children: [
                          Expanded(
                            child: _LeaveCard(
                              title: 'Casual Leave',
                              days: balance.casual,
                              icon: Icons.beach_access_rounded,
                              color: const Color(0xFF536DFE),
                              background: const Color(0xFFEEF1FF),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _LeaveCard(
                              title: 'Sick Leave',
                              days: balance.sick,
                              icon: Icons.medical_services_rounded,
                              color: const Color(0xFF12A886),
                              background: const Color(0xFFE9F8F3),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 25),

                    _SectionTitle(
                      title: 'Quick Actions',
                      subtitle: 'Manage your leave',
                    ),

                    const SizedBox(height: 13),

                    Row(
                      children: [
                        Expanded(
                          child: _QuickAction(
                            title: 'Apply Leave',
                            subtitle: 'Request time off',
                            icon: Icons.add_circle_outline_rounded,
                            color: primaryColor,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const LeaveRequestScreen(),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _QuickAction(
                            title: 'Leave History',
                            subtitle: 'View requests',
                            icon: Icons.history_rounded,
                            color: const Color(0xFF12A886),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const LeaveHistoryScreen(),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 25),

                    _SectionTitle(
                      title: 'Recent Attendance',
                      subtitle: 'Your latest activity',
                    ),

                    const SizedBox(height: 12),

                    if (latestEvents.isEmpty)
                      const _EmptyCard(message: 'No attendance records found.')
                    else
                      ...latestEvents.take(5).map((event) {
                        final isCheckIn = event.eventType == 'CHECK_IN';

                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFFEAEDF4)),
                          ),
                          child: Row(
                            children: [
                              Container(
                                height: 43,
                                width: 43,
                                decoration: BoxDecoration(
                                  color: isCheckIn
                                      ? const Color(0xFFE9F8F0)
                                      : const Color(0xFFFFF0E9),
                                  borderRadius: BorderRadius.circular(13),
                                ),
                                child: Icon(
                                  isCheckIn
                                      ? Icons.login_rounded
                                      : Icons.logout_rounded,
                                  color: isCheckIn
                                      ? Colors.green
                                      : Colors.deepOrange,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      isCheckIn ? 'Check In' : 'Check Out',
                                      style: const TextStyle(
                                        color: textColor,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      DateFormat(
                                        'dd MMM yyyy, hh:mm a',
                                      ).format(event.timestamp.toLocal()),
                                      style: const TextStyle(
                                        color: mutedColor,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              _StatusChip(status: event.status),
                            ],
                          ),
                        );
                      }),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _ProfileInfo extends StatelessWidget {
  final String label;
  final String value;

  const _ProfileInfo({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 10,
            letterSpacing: 0.8,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String subtitle;

  const _SectionTitle({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: textColor,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(subtitle, style: const TextStyle(color: mutedColor, fontSize: 12)),
      ],
    );
  }
}

class _AttendanceInfo extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const _AttendanceInfo({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              color: mutedColor,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(
              color: textColor,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _LeaveCard extends StatelessWidget {
  final String title;
  final int days;
  final IconData icon;
  final Color color;
  final Color background;

  const _LeaveCard({
    required this.title,
    required this.days,
    required this.icon,
    required this.color,
    required this.background,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEAEDF4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 40,
            width: 40,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(height: 14),
          Text(
            '$days Days',
            style: const TextStyle(
              color: textColor,
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              color: mutedColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        borderRadius: BorderRadius.circular(17),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: const Color(0xFFEAEDF4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 27),
              const SizedBox(height: 13),
              Text(
                title,
                style: const TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(color: mutedColor, fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String status;

  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final normalized = status.toUpperCase();

    final pending = normalized.contains('PENDING');
    final rejected = normalized.contains('REJECT');

    final color = pending
        ? const Color(0xFFD97706)
        : rejected
        ? const Color(0xFFDC2626)
        : const Color(0xFF16A34A);

    final label = pending
        ? 'Pending Sync'
        : rejected
        ? 'Rejected'
        : 'Synced';

    final icon = pending
        ? Icons.sync_rounded
        : rejected
        ? Icons.error_outline_rounded
        : Icons.check_circle_outline_rounded;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: color.withOpacity(0.09),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 48,
            width: 48,
            child: CircularProgressIndicator(
              strokeWidth: 4,
              color: primaryColor,
            ),
          ),
          SizedBox(height: 18),
          Text(
            'Preparing your dashboard...',
            style: TextStyle(color: mutedColor, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _SmallLoader extends StatelessWidget {
  const _SmallLoader();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 90,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
      ),
      child: const Center(
        child: CircularProgressIndicator(color: primaryColor, strokeWidth: 3),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              color: Colors.redAccent,
              size: 55,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: textColor,
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InlineError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _InlineError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.redAccent),
          const SizedBox(width: 10),
          Expanded(
            child: Text(message, style: const TextStyle(color: textColor)),
          ),
          IconButton(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  final String message;

  const _EmptyCard({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Text(message, style: const TextStyle(color: mutedColor)),
      ),
    );
  }
}
