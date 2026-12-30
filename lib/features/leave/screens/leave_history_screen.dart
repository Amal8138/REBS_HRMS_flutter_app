
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../provider/leave_provider.dart';

const Color _primary = Color(0xFF3157D5);
const Color _background = Color(0xFFF5F7FC);
const Color _dark = Color(0xFF17233C);
const Color _muted = Color(0xFF7B8498);

class LeaveHistoryScreen extends ConsumerWidget {
  const LeaveHistoryScreen({super.key});

  Color statusColor(String status) {
    switch (status.toUpperCase()) {
      case 'APPROVED':
        return const Color(0xFF16865D);
      case 'REJECTED':
        return const Color(0xFFCF4148);
      default:
        return const Color(0xFFE59A25);
    }
  }

  Color statusBackground(String status) {
    switch (status.toUpperCase()) {
      case 'APPROVED':
        return const Color(0xFFE8F7EF);
      case 'REJECTED':
        return const Color(0xFFFFEEEE);
      default:
        return const Color(0xFFFFF5E5);
    }
  }

  IconData statusIcon(String status) {
    switch (status.toUpperCase()) {
      case 'APPROVED':
        return Icons.check_circle_rounded;
      case 'REJECTED':
        return Icons.cancel_rounded;
      default:
        return Icons.pending_rounded;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requestsState = ref.watch(leaveRequestsProvider);

    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        ),
        title: const Text(
          'Leave History',
          style: TextStyle(
            color: _dark,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: RefreshIndicator(
        color: _primary,
        onRefresh: () async {
          ref.invalidate(leaveRequestsProvider);
          await ref.read(leaveRequestsProvider.future);
        },
        child: requestsState.when(
          loading: () => const _LoadingView(),
          error: (error, stack) => _ErrorView(
            onRetry: () => ref.invalidate(leaveRequestsProvider),
          ),
          data: (requests) {
            if (requests.isEmpty) {
              return const _EmptyView();
            }

            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 30),
              children: [
                const Text(
                  'Your Leave Activity',
                  style: TextStyle(
                    color: _dark,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Track all your leave requests and their status.',
                  style: TextStyle(
                    color: _muted,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 22),

                Container(
                  padding: const EdgeInsets.all(17),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF263FAD),
                        Color(0xFF5378F0),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(19),
                  ),
                  child: Row(
                    children: [
                      Container(
                        height: 46,
                        width: 46,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.18),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: const Icon(
                          Icons.event_note_rounded,
                          color: Colors.white,
                          size: 25,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Total Requests',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${requests.length} ${requests.length == 1 ? 'Request' : 'Requests'}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: Colors.white70,
                        size: 17,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'All Requests',
                        style: TextStyle(
                          color: _dark,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Text(
                      '${requests.length} Records',
                      style: const TextStyle(
                        color: _muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 13),

                ...requests.map((request) {
                  final color = statusColor(request.status);
                  final background = statusBackground(request.status);

                  String submittedDate = '--';

                  try {
                    submittedDate = DateFormat('dd MMM yyyy').format(
                      DateTime.parse(request.createdAt).toLocal(),
                    );
                  } catch (_) {
                    submittedDate = request.createdAt;
                  }

                  String startDate = request.startDate;
                  String endDate = request.endDate;

                  try {
                    startDate = DateFormat('dd MMM yyyy').format(
                      DateTime.parse(request.startDate),
                    );
                    endDate = DateFormat('dd MMM yyyy').format(
                      DateTime.parse(request.endDate),
                    );
                  } catch (_) {}

                  return Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(17),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(19),
                      border: Border.all(
                        color: const Color(0xFFE9ECF3),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              height: 43,
                              width: 43,
                              decoration: BoxDecoration(
                                color: request.leaveType.toUpperCase() == 'SICK'
                                    ? const Color(0xFFE9F8F3)
                                    : const Color(0xFFEEF1FF),
                                borderRadius: BorderRadius.circular(13),
                              ),
                              child: Icon(
                                request.leaveType.toUpperCase() == 'SICK'
                                    ? Icons.medical_services_rounded
                                    : Icons.beach_access_rounded,
                                color:
                                    request.leaveType.toUpperCase() == 'SICK'
                                        ? const Color(0xFF12A886)
                                        : _primary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${request.leaveType} Leave',
                                    style: const TextStyle(
                                      color: _dark,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${request.numberOfDays} ${request.numberOfDays == 1 ? 'Day' : 'Days'}',
                                    style: const TextStyle(
                                      color: _muted,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: background,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    statusIcon(request.status),
                                    color: color,
                                    size: 14,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    request.status,
                                    style: TextStyle(
                                      color: color,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 17),
                        const Divider(color: Color(0xFFEEF0F5)),
                        const SizedBox(height: 13),

                        Row(
                          children: [
                            Expanded(
                              child: _DateInfo(
                                label: 'START DATE',
                                value: startDate,
                              ),
                            ),
                            Expanded(
                              child: _DateInfo(
                                label: 'END DATE',
                                value: endDate,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(13),
                          decoration: BoxDecoration(
                            color: _background,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'REASON',
                                style: TextStyle(
                                  color: _muted,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 7),
                              Text(
                                request.reason,
                                style: const TextStyle(
                                  color: _dark,
                                  fontSize: 13,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 14),

                        Row(
                          children: [
                            const Icon(
                              Icons.access_time_rounded,
                              color: _muted,
                              size: 16,
                            ),
                            const SizedBox(width: 7),
                            const Text(
                              'Submitted on',
                              style: TextStyle(
                                color: _muted,
                                fontSize: 11,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              submittedDate,
                              style: const TextStyle(
                                color: _dark,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _DateInfo extends StatelessWidget {
  final String label;
  final String value;

  const _DateInfo({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: _muted,
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            color: _dark,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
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
              color: _primary,
              strokeWidth: 4,
            ),
          ),
          SizedBox(height: 17),
          Text(
            'Loading leave history...',
            style: TextStyle(
              color: _muted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 140),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 35),
          padding: const EdgeInsets.all(25),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
          ),
          child: const Column(
            children: [
              Icon(
                Icons.event_busy_rounded,
                size: 58,
                color: _primary,
              ),
              SizedBox(height: 17),
              Text(
                'No Leave Requests Yet',
                style: TextStyle(
                  color: _dark,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Your submitted leave requests will appear here.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _muted,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  final VoidCallback onRetry;

  const _ErrorView({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 150),
        const Icon(
          Icons.cloud_off_rounded,
          size: 55,
          color: Colors.redAccent,
        ),
        const SizedBox(height: 15),
        const Center(
          child: Text(
            'Unable to load leave requests',
            style: TextStyle(
              color: _dark,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: ElevatedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Try Again'),
            style: ElevatedButton.styleFrom(
              backgroundColor: _primary,
              foregroundColor: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}
